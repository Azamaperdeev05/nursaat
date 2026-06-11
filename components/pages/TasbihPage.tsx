import React, { useState, useMemo } from 'react';
import { useAppContext } from '../../context/AppContext';
import { RefreshCwIcon } from '../icons/RefreshCwIcon';
import { SettingsIcon } from '../icons/SettingsIcon';
import { XIcon } from '../icons/XIcon';
import { PlusIcon } from '../icons/PlusIcon';
import { TrashIcon } from '../icons/TrashIcon';
import { Dhikr } from '../../services/types';

const ChevronDownIcon = ({ className }: { className?: string }) => (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}>
        <polyline points="6 9 12 15 18 9"></polyline>
    </svg>
);

// Dhikr Management Modal Component
const DhikrManager = ({ isOpen, onClose }: { isOpen: boolean, onClose: () => void }) => {
    const { dhikrList, addCustomDhikr, deleteCustomDhikr } = useAppContext();
    const [newDhikrText, setNewDhikrText] = useState('');
    const [newDhikrTarget, setNewDhikrTarget] = useState(100);

    const handleAddDhikr = (e: React.FormEvent) => {
        e.preventDefault();
        if (newDhikrText.trim() && newDhikrTarget > 0) {
            addCustomDhikr(newDhikrText.trim(), newDhikrTarget);
            setNewDhikrText('');
            setNewDhikrTarget(100);
        }
    };
    
    return (
        <div className={`fixed inset-0 z-50 transform transition-all duration-300 ${isOpen ? 'opacity-100' : 'opacity-0 pointer-events-none'}`}>
            <div className="absolute inset-0 bg-black/40 backdrop-blur-sm" onClick={onClose}></div>
            <div className={`absolute bottom-0 left-0 right-0 bg-gray-100 dark:bg-gray-900 rounded-t-2xl shadow-xl transition-transform duration-300 ease-in-out ${isOpen ? 'translate-y-0' : 'translate-y-full'}`} style={{ paddingBottom: 'env(safe-area-inset-bottom)' }}>
                <div className="flex justify-between items-center p-4 border-b border-gray-200 dark:border-white/10">
                    <h2 className="text-lg font-bold">Зікірлерді басқару</h2>
                    <button onClick={onClose} className="p-2 rounded-full hover:bg-gray-200 dark:hover:bg-white/10">
                        <XIcon className="w-6 h-6" />
                    </button>
                </div>
                <div className="p-4 max-h-[60vh] overflow-y-auto">
                    <ul className="space-y-2 mb-4">
                        {dhikrList.map(dhikr => (
                            <li key={dhikr.id} className="flex items-center justify-between bg-white dark:bg-white/5 p-3 rounded-lg">
                                <div>
                                    <p className="font-semibold">{dhikr.text}</p>
                                    <p className="text-sm text-gray-500 dark:text-gray-400">Мақсат: {dhikr.target}</p>
                                </div>
                                {dhikr.isCustom && (
                                    <button onClick={() => deleteCustomDhikr(dhikr.id)} className="p-2 text-gray-500 hover:text-red-500 rounded-full hover:bg-red-500/10">
                                        <TrashIcon className="w-5 h-5" />
                                    </button>
                                )}
                            </li>
                        ))}
                    </ul>
                    <form onSubmit={handleAddDhikr} className="p-4 bg-white dark:bg-white/10 rounded-lg border border-gray-200 dark:border-white/20">
                        <h3 className="font-semibold mb-2">Жаңа зікір қосу</h3>
                        <div className="space-y-3">
                            <input
                                type="text"
                                value={newDhikrText}
                                onChange={e => setNewDhikrText(e.target.value)}
                                placeholder="Зікір мәтіні (мысалы, 'Астағфируллаһ')"
                                className="w-full px-4 py-2 bg-gray-100 dark:bg-gray-800 border border-gray-300 dark:border-white/20 rounded-lg focus:ring-2 focus:ring-islamic-green focus:outline-none transition-colors"
                            />
                            <input
                                type="number"
                                value={newDhikrTarget}
                                onChange={e => setNewDhikrTarget(parseInt(e.target.value, 10))}
                                placeholder="Саны"
                                className="w-full px-4 py-2 bg-gray-100 dark:bg-gray-800 border border-gray-300 dark:border-white/20 rounded-lg focus:ring-2 focus:ring-islamic-green focus:outline-none transition-colors"
                            />
                            <button type="submit" className="w-full flex items-center justify-center gap-2 bg-islamic-green text-white font-bold py-3 px-4 rounded-lg hover:bg-opacity-90 transition-all disabled:opacity-50" disabled={!newDhikrText.trim() || !newDhikrTarget}>
                                <PlusIcon className="w-5 h-5" />
                                Қосу
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    );
};

// Main Tasbih Page Component
export const TasbihPage = () => {
    const { dhikrList, tasbihState, selectDhikr, incrementCount, resetCount } = useAppContext();
    const [isAnimating, setIsAnimating] = useState(false);
    const [isDhikrSelectorOpen, setIsDhikrSelectorOpen] = useState(false);
    const [isManagerOpen, setIsManagerOpen] = useState(false);

    const activeDhikr = useMemo(() => dhikrList.find(d => d.id === tasbihState.currentDhikrId) || dhikrList[0], [dhikrList, tasbihState.currentDhikrId]);
    const currentCount = tasbihState.counts[activeDhikr.id] || 0;
    const targetCount = activeDhikr.target;
    const progress = (currentCount / targetCount) * 100;

    const handleTap = () => {
        if (currentCount < targetCount) {
            incrementCount();
            
            // Haptic feedback
            if (navigator.vibrate) {
                navigator.vibrate(50);
            }
            
            // Animation
            setIsAnimating(true);
            setTimeout(() => setIsAnimating(false), 200);

            if (currentCount + 1 === targetCount) {
                // Vibrate longer when target is reached
                if (navigator.vibrate) {
                    setTimeout(() => navigator.vibrate([100, 50, 100]), 50);
                }
            }
        }
    };
    
    const handleSelectDhikr = (dhikr: Dhikr) => {
        selectDhikr(dhikr.id);
        setIsDhikrSelectorOpen(false);
    };

    return (
      <>
        <div className="h-full flex flex-col items-center justify-between p-4 bg-gray-100 dark:bg-black text-center select-none" style={{ paddingBottom: 'calc(var(--bottom-nav-h, 72px) + 1rem)'}}>
            
            {/* Header / Dhikr Selector */}
            <div className="relative w-full max-w-sm z-10">
                <button onClick={() => setIsDhikrSelectorOpen(!isDhikrSelectorOpen)} className="w-full bg-white dark:bg-white/10 dark:backdrop-blur-sm shadow-md border border-gray-200 dark:border-white/20 rounded-2xl p-4 flex justify-between items-center">
                    <span className="text-lg font-bold">{activeDhikr.text}</span>
                    <ChevronDownIcon className={`w-6 h-6 text-gray-500 transition-transform ${isDhikrSelectorOpen ? 'rotate-180' : ''}`} />
                </button>
                {isDhikrSelectorOpen && (
                    <div className="absolute top-full mt-2 w-full bg-white dark:bg-gray-800 shadow-xl rounded-2xl border border-gray-200 dark:border-white/20 overflow-hidden animate-fade-in">
                        <ul className="max-h-60 overflow-y-auto">
                            {dhikrList.map(dhikr => (
                                <li key={dhikr.id}>
                                    <button onClick={() => handleSelectDhikr(dhikr)} className={`w-full text-left p-4 hover:bg-gray-100 dark:hover:bg-white/10 ${activeDhikr.id === dhikr.id ? 'font-bold text-islamic-green' : ''}`}>
                                        {dhikr.text}
                                    </button>
                                </li>
                            ))}
                        </ul>
                    </div>
                )}
            </div>

            {/* Main Counter */}
            <div className="relative flex-grow flex items-center justify-center w-full my-4">
                <div 
                    onClick={handleTap} 
                    className={`relative w-64 h-64 md:w-80 md:h-80 rounded-full flex flex-col items-center justify-center cursor-pointer transition-transform duration-100 active:scale-95 ${isAnimating ? 'scale-105' : ''}`}
                    role="button"
                    tabIndex={0}
                    aria-label="Count"
                    onKeyDown={(e) => { if(e.key === ' ' || e.key === 'Enter') handleTap()}}
                >
                    {/* Progress Circle */}
                    <svg className="absolute w-full h-full" viewBox="0 0 100 100">
                        <circle className="text-gray-200 dark:text-white/10" strokeWidth="8" stroke="currentColor" fill="transparent" r="46" cx="50" cy="50" />
                        <circle
                            className="text-islamic-green"
                            strokeWidth="8"
                            strokeDasharray={2 * Math.PI * 46}
                            strokeDashoffset={(2 * Math.PI * 46) * (1 - progress / 100)}
                            strokeLinecap="round"
                            stroke="currentColor"
                            fill="transparent"
                            r="46"
                            cx="50"
                            cy="50"
                            style={{ transform: 'rotate(-90deg)', transformOrigin: '50% 50%', transition: 'stroke-dashoffset 0.3s ease' }}
                        />
                    </svg>
                    
                    {/* Background */}
                    <div className="absolute inset-0 bg-white dark:bg-white/5 rounded-full shadow-2xl"></div>
                    
                    {/* Text Content */}
                    <div className="relative z-10">
                        <span className="text-7xl md:text-8xl font-bold text-gray-900 dark:text-white transition-colors">
                            {currentCount}
                        </span>
                        <p className="text-2xl text-gray-500 dark:text-gray-400">/ {targetCount}</p>
                    </div>
                </div>
            </div>

            {/* Action Buttons */}
            <div className="flex items-center justify-center gap-8 w-full max-w-sm">
                <button onClick={resetCount} className="w-16 h-16 bg-white dark:bg-white/10 shadow-lg rounded-full flex items-center justify-center text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-white/20 transition-all" aria-label="Reset count">
                    <RefreshCwIcon className="w-6 h-6"/>
                </button>
                <button onClick={() => setIsManagerOpen(true)} className="w-16 h-16 bg-white dark:bg-white/10 shadow-lg rounded-full flex items-center justify-center text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-white/20 transition-all" aria-label="Manage dhikr list">
                    <SettingsIcon className="w-6 h-6"/>
                </button>
            </div>
        </div>
        <DhikrManager isOpen={isManagerOpen} onClose={() => setIsManagerOpen(false)} />
      </>
    );
};
