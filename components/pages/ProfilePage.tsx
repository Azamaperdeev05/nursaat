import React, { useState, useEffect, useRef, useMemo } from 'react';
import { UserIcon } from '../icons/UserIcon';
import { useAppContext } from '../../context/AppContext';
import { DuaCard } from '../DuaCard';
import { ThemeToggle } from '../ThemeToggle';
import { CameraIcon } from '../icons/CameraIcon';
import { BellIcon } from '../icons/BellIcon';
import { TourStep, GuidedTour } from '../GuidedTour';
import { TrendingUpIcon } from '../icons/TrendingUpIcon';
import { HashIcon } from '../icons/HashIcon';
import { EyeIcon } from '../icons/EyeIcon';

const EditIcon = ({className}: {className?: string}) => (
    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className={className}>
        <path d="M17 3a2.828 2.828 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5L17 3z"></path>
    </svg>
);

const HeartIcon = ({ className }: { className?: string }) => (
  <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" strokeWidth="1" strokeLinecap="round" strokeLinejoin="round" className={className}>
      <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
  </svg>
);

const ChevronRightIcon = ({ className }: { className?: string }) => (
    <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className={className}>
        <polyline points="9 18 15 12 9 6"></polyline>
    </svg>
);

const ChevronDownIcon = ({ className }: { className?: string }) => (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}>
        <polyline points="6 9 12 15 18 9"></polyline>
    </svg>
);

const SettingRowToggle = ({ label, checked, onChange, disabled = false }: { label: string; checked: boolean; onChange: (checked: boolean) => void; disabled?: boolean; }) => (
    <div className="flex justify-between items-center p-4">
        <span className={`text-gray-800 dark:text-gray-200 ${disabled ? 'opacity-50' : ''}`}>{label}</span>
        <label htmlFor={`toggle-${label.replace(/\s+/g, '-')}`} className={`relative inline-flex items-center ${disabled ? 'cursor-not-allowed' : 'cursor-pointer'}`}>
            <input 
                type="checkbox" 
                checked={checked}
                onChange={(e) => !disabled && onChange(e.target.checked)}
                id={`toggle-${label.replace(/\s+/g, '-')}`} 
                className="sr-only peer"
                disabled={disabled}
            />
            <div className={`w-11 h-6 bg-gray-200 dark:bg-gray-700 rounded-full peer peer-checked:after:translate-x-full rtl:peer-checked:after:-translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:start-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all dark:border-gray-600 ${disabled ? 'opacity-50' : 'peer-checked:bg-islamic-green'}`}></div>
        </label>
    </div>
);

const StatCard = ({ icon, label, value, colorClass }: { icon: React.ReactNode; label: string; value: string | number; colorClass: string; }) => (
    <div className="bg-white dark:bg-white/10 p-4 rounded-2xl flex items-center gap-4 border border-gray-200 dark:border-white/20 shadow-sm">
        <div className={`p-3 rounded-xl ${colorClass}`}>
            {icon}
        </div>
        <div>
            <p className="text-2xl font-bold text-gray-900 dark:text-white">{value}</p>
            <p className="text-sm text-gray-600 dark:text-gray-400">{label}</p>
        </div>
    </div>
);

export const ProfilePage = () => {
    const { allDuas, savedDuas, userProfile, updateUserProfile, duaDisplaySettings, updateDuaDisplaySettings, notificationSettings, updateNotificationSettings, tutorialStatus, markTutorialAsSeen, userStats, logDuaView, totalDhikrCount } = useAppContext();
    const [isEditing, setIsEditing] = useState(false);
    const [tempName, setTempName] = useState(userProfile?.name || '');
    const [expandedDuaId, setExpandedDuaId] = useState<string | null>(null);
    const [notificationPermission, setNotificationPermission] = useState(Notification.permission);
    const fileInputRef = useRef<HTMLInputElement>(null);

    const mostReadDuaInfo = useMemo(() => {
        const { duaViewCounts } = userStats;
        if (!duaViewCounts || Object.keys(duaViewCounts).length === 0) {
            return null;
        }
    
        const mostReadId = Object.keys(duaViewCounts).reduce((a, b) => 
            duaViewCounts[a] > duaViewCounts[b] ? a : b
        );
    
        const dua = allDuas.find(d => d.id === mostReadId);
        if (!dua) return null;
        
        return {
            dua,
            count: duaViewCounts[mostReadId],
        };
    }, [userStats.duaViewCounts, allDuas]);

    const tourSteps: TourStep[] = [
      {
        selector: '#profile-info-section',
        title: 'Жеке профиль',
        content: 'Бұл жерде сіз профиль суретіңізді және есіміңізді жеке қалауыңыз бойынша өзгерте аласыз.',
        position: 'bottom',
      },
      {
        selector: '#profile-settings-sections',
        title: 'Баптаулар',
        content: 'Қосымшаның көрінісін, тілін, дұғалардың көрсетілуін және еске салғыштарды осы жерден баптайсыз.',
        position: 'right',
      },
      {
        selector: '#profile-saved-duas-section',
        title: 'Сақталған дұғалар',
        content: 'Таңдаулыға қосқан барлық дұғаларыңызды осы тізімнен тауып, басқара аласыз.',
        position: 'left',
      },
    ];

    useEffect(() => {
        if (userProfile) {
            setTempName(userProfile.name);
        }
    }, [userProfile]);

    const handleAvatarClick = () => {
        fileInputRef.current?.click();
    };
    
    const handleAvatarChange = (e: React.ChangeEvent<HTMLInputElement>) => {
        if (e.target.files && e.target.files[0] && userProfile) {
            const file = e.target.files[0];
            if (file.size > 2 * 1024 * 1024) { // 2MB limit
                alert("Файл өлшемі тым үлкен. 2MB-тан кіші файл таңдаңыз.");
                return;
            }
            const reader = new FileReader();
            reader.onloadend = () => {
                updateUserProfile({ ...userProfile, avatar: reader.result as string });
            };
            reader.readAsDataURL(file);
        }
    };

    const handleNameChange = (e: React.ChangeEvent<HTMLInputElement>) => {
        setTempName(e.target.value);
    };
    
    const handleNameSave = () => {
        if (tempName.trim() && userProfile) {
            updateUserProfile({ ...userProfile, name: tempName.trim() });
        } else {
            setTempName(userProfile?.name || ''); // Reset if empty
        }
        setIsEditing(false);
    };
    
    const handleEditClick = () => {
        setIsEditing(true);
    }
    
    const handleNotificationToggle = async () => {
        if (notificationSettings.enabled) {
            // User is disabling notifications.
            updateNotificationSettings({ enabled: false });
            return;
        }

        // User is enabling notifications.
        if (Notification.permission === 'granted') {
            updateNotificationSettings({ enabled: true });
            return;
        }
        
        if (Notification.permission === 'denied') {
            // The UI should already be disabled, but this prevents any action.
            alert("Хабарламалар бұғатталған. Жалғастыру үшін браузеріңіздің немесе телефоныңыздың баптауларынан рұқсатты өзгертіңіз.");
            return;
        }

        // At this point, permission must be 'default'.
        try {
            const permission = await Notification.requestPermission();
            setNotificationPermission(permission); // Update state to re-render UI.
            if (permission === 'granted') {
                updateNotificationSettings({ enabled: true });
            }
            // If denied, we don't need to do anything as enabled is already false.
        } catch (err) {
            console.error("Notification permission request failed:", err);
        }
    };

    const handleExpandDua = (duaId: string) => {
        const isExpanded = expandedDuaId === duaId;
        // We only log a view when the dua is opened, not when it's closed.
        if (!isExpanded) {
            logDuaView(duaId);
            setExpandedDuaId(duaId);
        } else {
            setExpandedDuaId(null);
        }
    };

    return (
        <>
        {!tutorialStatus.profile && <GuidedTour tourKey="profile" steps={tourSteps} onComplete={() => markTutorialAsSeen('profile')} />}
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
            {/* User Info Section */}
            <section id="profile-info-section" className="flex flex-col items-center text-center">
                <div 
                    onClick={handleAvatarClick} 
                    onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') handleAvatarClick()}}
                    role="button"
                    tabIndex={0}
                    aria-label="Профиль суретін өзгерту"
                    className="relative mb-4 cursor-pointer group"
                >
                     <div className="w-28 h-28 rounded-full bg-gray-200 dark:bg-white/10 border-2 border-gray-300 dark:border-white/20 flex items-center justify-center overflow-hidden group-focus-within:ring-2 group-focus-within:ring-offset-2 group-focus-within:ring-offset-gray-50 dark:group-focus-within:ring-offset-black group-focus-within:ring-islamic-green transition-all">
                        {userProfile?.avatar ? (
                            <img src={userProfile.avatar} alt="Профиль суреті" className="w-full h-full object-cover" />
                        ) : (
                            <UserIcon className="w-12 h-12 text-islamic-green"/>
                        )}
                    </div>
                    <div 
                        className="absolute bottom-0 -right-1 bg-white dark:bg-gray-800 p-2 rounded-full border-2 border-gray-300 dark:border-white/20 shadow-md"
                        aria-hidden="true"
                    >
                         <CameraIcon className="w-5 h-5 text-gray-600 dark:text-gray-300" />
                    </div>
                    <input
                        type="file"
                        ref={fileInputRef}
                        onChange={handleAvatarChange}
                        className="hidden"
                        accept="image/png, image/jpeg, image/webp, image/gif"
                    />
                </div>

                {isEditing ? (
                    <form onSubmit={(e) => { e.preventDefault(); handleNameSave(); }} className="flex items-center gap-2 w-full max-w-xs">
                         <input
                            type="text"
                            value={tempName}
                            onChange={handleNameChange}
                            onBlur={handleNameSave}
                            className="w-full text-center text-2xl font-bold text-gray-900 dark:text-white bg-transparent border-b-2 border-islamic-green focus:outline-none p-1"
                            autoFocus
                        />
                    </form>
                ) : (
                    <div className="flex items-center gap-2">
                        <h2 className="text-2xl font-bold text-gray-900 dark:text-white">{userProfile?.name || 'Пайдаланушы'}</h2>
                        <button onClick={handleEditClick} className="text-gray-500 dark:text-gray-400 hover:text-black dark:hover:text-white p-1" aria-label="Есімді өзгерту">
                            <EditIcon />
                        </button>
                    </div>
                )}
            </section>
            
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
                <div id="profile-settings-sections" className="space-y-8 lg:col-span-1">
                    {/* Statistics Section */}
                    <section>
                        <h3 className="text-xl font-bold text-gray-900 dark:text-white mb-4">Статистика және прогресс</h3>
                        <div className="grid grid-cols-2 gap-4">
                            <StatCard 
                                icon={<TrendingUpIcon className="w-6 h-6 text-white"/>} 
                                label="Күндік серия" 
                                value={userStats.streak} 
                                colorClass="bg-orange-500"
                            />
                            <StatCard 
                                icon={<HashIcon className="w-6 h-6 text-white"/>} 
                                label="Жалпы зікір" 
                                value={totalDhikrCount} 
                                colorClass="bg-blue-500"
                            />
                             <StatCard 
                                icon={<HeartIcon className="w-6 h-6 text-white"/>} 
                                label="Сақталған" 
                                value={savedDuas.length} 
                                colorClass="bg-red-500"
                            />
                        </div>
                        {mostReadDuaInfo && (
                            <div className="mt-4 bg-white dark:bg-white/10 p-4 rounded-2xl border border-gray-200 dark:border-white/20 shadow-sm">
                                <p className="text-sm text-gray-500 dark:text-gray-400 mb-2">Ең көп оқылған</p>
                                <div className="flex items-center gap-4">
                                    <div className="bg-teal-500 p-3 rounded-xl">
                                        <EyeIcon className="w-6 h-6 text-white"/>
                                    </div>
                                    <div className="flex-1 min-w-0">
                                        <p className="font-semibold text-gray-900 dark:text-white truncate">{mostReadDuaInfo.dua.title}</p>
                                        <p className="text-sm text-gray-600 dark:text-gray-400">{mostReadDuaInfo.count} рет</p>
                                    </div>
                                </div>
                            </div>
                        )}
                    </section>

                     {/* Settings Section */}
                    <section>
                        <h3 className="text-xl font-bold text-gray-900 dark:text-white mb-4">Жалпы баптаулар</h3>
                        <div className="bg-white dark:bg-white/10 rounded-2xl divide-y divide-gray-200 dark:divide-white/10 border border-gray-200 dark:border-white/20 shadow-sm">
                            <div className="flex justify-between items-center p-4">
                                <span className="text-gray-800 dark:text-gray-200">Тіл</span>
                                <div className="flex items-center gap-2">
                                   <span className="font-semibold text-gray-500 dark:text-gray-400">Қазақша</span>
                                   <ChevronRightIcon className="text-gray-400 dark:text-gray-500"/>
                                </div>
                            </div>
                             <div className="flex justify-between items-center p-4">
                                <span className="text-gray-800 dark:text-gray-200">Көрініс</span>
                                <ThemeToggle />
                            </div>
                        </div>
                    </section>

                     {/* Notification Settings Section */}
                    <section>
                        <h3 className="text-xl font-bold text-gray-900 dark:text-white mb-4">Еске салғыштар</h3>
                        <div className="bg-white dark:bg-white/10 rounded-2xl p-4 border border-gray-200 dark:border-white/20 shadow-sm space-y-4">
                            <div className="flex items-start gap-4">
                                <div className="bg-islamic-green/10 text-islamic-green p-3 rounded-xl">
                                    <BellIcon className="w-6 h-6" />
                                </div>
                                <div className="flex-grow">
                                    <h4 className="font-semibold text-gray-900 dark:text-white">Push-хабарламалар</h4>
                                    <p className="text-sm text-gray-500 dark:text-gray-400">Күнделікті рухани еске салулар.</p>
                                </div>
                                <div className="ml-auto flex-shrink-0 pt-1">
                                    <label className={`relative inline-flex items-center ${notificationPermission === 'denied' ? 'cursor-not-allowed' : 'cursor-pointer'}`}>
                                        <input 
                                            type="checkbox" 
                                            checked={notificationSettings.enabled && notificationPermission === 'granted'}
                                            onChange={handleNotificationToggle}
                                            className="sr-only peer"
                                            disabled={notificationPermission === 'denied'}
                                        />
                                        <div className={`w-11 h-6 bg-gray-200 dark:bg-gray-700 rounded-full peer peer-checked:after:translate-x-full rtl:peer-checked:after:-translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:start-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all dark:border-gray-600 ${notificationPermission === 'denied' ? 'opacity-50' : 'peer-checked:bg-islamic-green'}`}></div>
                                    </label>
                                </div>
                            </div>
                            
                            {notificationPermission === 'denied' && (
                                <div className="text-xs text-center text-red-600 dark:text-red-400 bg-red-500/10 p-3 rounded-lg">
                                    Хабарламалар бұғатталған. Жалғастыру үшін браузеріңіздің немесе телефоныңыздың баптауларынан рұқсатты өзгертіңіз.
                                </div>
                            )}

                            {notificationPermission === 'default' && !notificationSettings.enabled && (
                                 <div className="text-xs text-center text-blue-600 dark:text-blue-400 bg-blue-500/10 p-3 rounded-lg animate-fade-in">
                                    Күнделікті еске салғыштарды алу үшін жоғарыдағы қосқышты басыңыз.
                                </div>
                            )}
                        </div>
                    </section>

                    <section>
                        <h3 className="text-xl font-bold text-gray-900 dark:text-white mb-4">Дұға көрінісі</h3>
                        <div className="bg-white dark:bg-white/10 rounded-2xl divide-y divide-gray-200 dark:divide-white/10 border border-gray-200 dark:border-white/20 shadow-sm">
                            <SettingRowToggle 
                                label="Арабша мәтін" 
                                checked={duaDisplaySettings.showArabic} 
                                onChange={(val) => updateDuaDisplaySettings({ showArabic: val })}
                            />
                            <SettingRowToggle 
                                label="Транскрипция" 
                                checked={duaDisplaySettings.showTransliteration} 
                                onChange={(val) => updateDuaDisplaySettings({ showTransliteration: val })}
                            />
                            <SettingRowToggle 
                                label="Қазақша аударма" 
                                checked={duaDisplaySettings.showTranslation} 
                                onChange={(val) => updateDuaDisplaySettings({ showTranslation: val })}
                            />
                        </div>
                    </section>
                </div>
                
                <div id="profile-saved-duas-section" className="lg:col-span-2">
                    {/* Saved Duas Section */}
                    <section>
                        <h3 className="text-xl font-bold text-gray-900 dark:text-white mb-4">Менің сақталған дұғаларым</h3>
                        <div className="space-y-4">
                            {savedDuas.length > 0 ? (
                                <div className="space-y-2">
                                    {savedDuas.map(dua => {
                                        const isExpanded = expandedDuaId === dua.id;
                                        return (
                                        <div key={dua.id} className="bg-white dark:bg-white/10 rounded-2xl border border-gray-200 dark:border-white/20 shadow-sm overflow-hidden transition-all duration-300">
                                            <button
                                                onClick={() => handleExpandDua(dua.id)}
                                                className="w-full flex justify-between items-center p-4 text-left hover:bg-gray-50 dark:hover:bg-white/5 transition-colors"
                                                aria-expanded={isExpanded}
                                                aria-controls={`dua-content-${dua.id}`}
                                            >
                                                <span className="font-semibold text-gray-800 dark:text-gray-200">{dua.title}</span>
                                                <ChevronDownIcon className={`w-5 h-5 text-gray-500 transition-transform duration-300 ${isExpanded ? 'rotate-180' : ''}`} />
                                            </button>
                                            <div 
                                                className={`transition-all duration-500 ease-in-out ${isExpanded ? 'max-h-[1000px] opacity-100' : 'max-h-0 opacity-0'}`} 
                                                style={{ overflow: 'hidden' }}
                                                id={`dua-content-${dua.id}`}
                                            >
                                                <div className="py-4 px-6 border-t border-gray-200 dark:border-white/10">
                                                    <DuaCard dua={dua} />
                                                </div>
                                            </div>
                                        </div>
                                        );
                                    })}
                                </div>
                            ) : (
                                <div className="text-center text-gray-500 dark:text-gray-400 py-8 px-4 bg-gray-100 dark:bg-white/5 rounded-2xl border border-dashed border-gray-300 dark:border-white/20">
                                    <p className="font-semibold mb-2">Сақталған дұғалар тізімі бос</p>
                                    <p className="text-sm">Жүрекше белгісін басып, ұнаған дұғаңызды осы жерге қосыңыз.</p>
                                </div>
                            )}
                        </div>
                    </section>
                </div>
            </div>
        </div>
        </>
    );
};