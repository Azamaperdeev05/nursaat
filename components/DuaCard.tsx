import React, { useRef, useState } from 'react';
import { Dua } from '../services/types';
import { useAppContext } from '../context/AppContext';
import * as htmlToImage from 'html-to-image';
import { ShareIcon } from './icons/ShareIcon';
import { Spinner } from './Spinner';
import { CopyIcon } from './icons/CopyIcon';
import { CheckIcon } from './icons/CheckIcon';

const HeartIcon = ({ className, filled }: { className?: string; filled?: boolean }) => (
  <svg
    xmlns="http://www.w3.org/2000/svg"
    className={className}
    width="24"
    height="24"
    viewBox="0 0 24 24"
    fill={filled ? 'currentColor' : 'none'}
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
  >
    <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
  </svg>
);

interface DuaCardProps {
  dua: Partial<Dua>;
}

export const DuaCard: React.FC<DuaCardProps> = ({ dua }) => {
  const { theme, saveDua, unsaveDua, isDuaSaved, duaDisplaySettings, activeDuaId, setActiveDuaId } = useAppContext();
  const cardRef = useRef<HTMLDivElement>(null);
  const timerRef = useRef<number | null>(null);
  const [isSharing, setIsSharing] = useState(false);
  const [isCopied, setIsCopied] = useState(false);
  const [isAnimatingHeart, setIsAnimatingHeart] = useState(false);
      
  const canBeSaved = dua.id !== undefined;
  const isSaved = canBeSaved && isDuaSaved(dua.id!);
  const isActive = activeDuaId === dua.id;

  const handleInteractionStart = () => {
    if (!canBeSaved) return;
    timerRef.current = window.setTimeout(() => {
      setActiveDuaId(dua.id!);
    }, 500); // 500ms for long press
  };

  const handleInteractionEnd = () => {
    if (timerRef.current) {
      clearTimeout(timerRef.current);
      timerRef.current = null;
    }
  };
  
  const handleSaveToggle = () => {
    if (!canBeSaved) return;
    
    if (isSaved) {
      unsaveDua(dua.id!);
    } else {
      saveDua(dua as Dua);
      setIsAnimatingHeart(true);
      setTimeout(() => setIsAnimatingHeart(false), 400);
    }
    setActiveDuaId(null);
  };

  const handleCopy = async () => {
    if (!navigator.clipboard) {
        alert("Көшіру бұл браузерде қолжетімді емес.");
        return;
    }

    const textToCopy = [
        dua.title,
        dua.arabic,
        dua.transliteration_kz,
        dua.translation_kz,
    ].filter(Boolean).join('\n\n');

    try {
        await navigator.clipboard.writeText(textToCopy);
        setIsCopied(true);
        setTimeout(() => {
            setIsCopied(false);
            setActiveDuaId(null);
        }, 1500);
    } catch (err) {
        console.error('Failed to copy: ', err);
        alert("Мәтінді көшіру мүмкін болмады.");
    }
  };


  const handleShare = async () => {
    if (!cardRef.current || !navigator.share) {
      alert("Бөлісу бұл құрылғыда қолжетімді емес.");
      return;
    }
    
    setIsSharing(true);
    
    // Temporarily deactivate to remove border/transform for clean screenshot
    setActiveDuaId(null); 
    // Wait for state to apply and animation to finish
    await new Promise(resolve => setTimeout(resolve, 350)); 
    
    try {
        const cardElement = cardRef.current;
        const dataUrl = await htmlToImage.toPng(cardElement, {
            backgroundColor: theme === 'dark' ? '#0F0F0F' : '#FFFFFF',
            pixelRatio: 2,
            // Temporarily set a specific width to avoid layout shifts during capture
            width: cardElement.offsetWidth,
            height: cardElement.offsetHeight,
        });

        const blob = await (await fetch(dataUrl)).blob();
        const file = new File([blob], "dua.png", { type: "image/png" });

        if (navigator.canShare && navigator.canShare({ files: [file] })) {
            await navigator.share({
                files: [file],
                title: `Dua: ${dua.title || 'NurSaat-тан дұға'}`,
                text: `${dua.title || ''}\n\n${dua.translation_kz}\n\nNurSaat қолданбасынан бөлісілді.`
            });
        } else {
            throw new Error("Cannot share files on this browser.");
        }
    } catch (err) {
        console.error("Share failed:", err);
        alert("Бөлісу мүмкін болмады. Кейінірек қайталап көріңіз.");
    } finally {
        setIsSharing(false);
        // No need to reactivate, user can long-press again if they wish.
    }
  };

  return (
    <div 
      className={`relative select-none ${isActive ? 'z-40' : ''}`}
      onMouseDown={handleInteractionStart}
      onMouseUp={handleInteractionEnd}
      onMouseLeave={handleInteractionEnd}
      onTouchStart={handleInteractionStart}
      onTouchEnd={handleInteractionEnd}
      onTouchCancel={handleInteractionEnd}
      onClick={(e) => {
        if(isActive) {
            e.stopPropagation();
            setActiveDuaId(null);
        }
      }}
    >
      <div 
        ref={cardRef} 
        className={`bg-white dark:bg-white/10 dark:backdrop-blur-lg rounded-2xl p-6 border shadow-md dark:shadow-lg transition-all duration-300 ease-in-out relative overflow-hidden w-full
        ${isActive ? 'border-islamic-green shadow-islamic-green/20' : 'border-gray-200 dark:border-white/20'}`}>
        
        {dua.title && <h3 className="text-lg font-bold text-islamic-green mb-4 pr-2 break-words">{dua.title}</h3>}
        
        {duaDisplaySettings.showArabic && dua.arabic && (
          <p dir="rtl" className="font-serif text-3xl text-right text-gray-800 dark:text-white leading-relaxed mb-4 break-words">
            {dua.arabic}
          </p>
        )}

        {duaDisplaySettings.showTransliteration && dua.transliteration_kz && (
          <p className="text-gray-500 dark:text-gray-300 italic mb-4 break-words">
            {dua.transliteration_kz}
          </p>
        )}
        
        {duaDisplaySettings.showTranslation && dua.translation_kz && (
          <p className="text-gray-700 dark:text-gray-200 leading-relaxed break-words">
            {dua.translation_kz}
          </p>
        )}
        
        <div className="absolute bottom-2 right-3 text-xs text-gray-400/50 dark:text-white/20 font-serif opacity-70">
            NurSaat
        </div>
      </div>
      
      {/* Action Buttons */}
      {canBeSaved && (
        <div 
            onClick={(e) => e.stopPropagation()}
            className={`absolute top-1/2 right-3 -translate-y-1/2 flex flex-col gap-3 transition-all duration-300 ease-in-out
            ${isActive ? 'opacity-100 translate-x-0' : 'opacity-0 pointer-events-none translate-x-[100%]'}`}
        >
            <button
                onClick={handleShare}
                disabled={isSharing}
                className="w-12 h-12 rounded-full bg-white dark:bg-gray-700 shadow-lg flex items-center justify-center text-islamic-green hover:bg-gray-100 dark:hover:bg-gray-600 transition-all disabled:opacity-50"
                aria-label="Бөлісу"
            >
                {isSharing ? <Spinner /> : <ShareIcon className="w-6 h-6" />}
            </button>
            <button
                onClick={handleCopy}
                className="w-12 h-12 rounded-full bg-white dark:bg-gray-700 shadow-lg flex items-center justify-center text-islamic-green hover:bg-gray-100 dark:hover:bg-gray-600 transition-all"
                aria-label="Мәтінді көшіру"
            >
                {isCopied ? <CheckIcon className="w-6 h-6" /> : <CopyIcon className="w-6 h-6" />}
            </button>
            <button 
                onClick={handleSaveToggle}
                className={`w-12 h-12 rounded-full bg-white dark:bg-gray-700 shadow-lg flex items-center justify-center transition-all ${isSaved ? 'text-red-500' : 'text-gray-500 dark:text-gray-400 hover:text-red-500/80'}`}
                aria-label={isSaved ? 'Сақтаудан алу' : 'Сақтаулыға қосу'}
            >
                <HeartIcon filled={isSaved} className={`w-6 h-6 transition-transform ${isAnimatingHeart ? 'animate-heart-pop' : ''}`} />
            </button>
        </div>
      )}
    </div>
  );
};