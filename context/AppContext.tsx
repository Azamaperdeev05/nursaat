import React, { createContext, useState, useContext, ReactNode, useEffect, useMemo } from 'react';
import { Page, Dua, UserProfile, DuaDisplaySettings, NotificationSettings, LastNotificationSent, ChatSession, ChatMessage, TutorialStatus, Dhikr, TasbihState, UserStats } from '../services/types';
import { duas } from '../data/duas';
import { reminderNotifications } from '../data/notifications';
import { defaultDhikrList } from '../data/dhikr';

type Theme = 'light' | 'dark';

interface AppContextType {
  activePage: Page;
  setActivePage: (page: Page) => void;
  allDuas: Dua[];
  savedDuas: Dua[];
  saveDua: (dua: Dua) => void;
  unsaveDua: (duaId: string) => void;
  isDuaSaved: (duaId: string) => boolean;
  userProfile: UserProfile | null;
  updateUserProfile: (profile: UserProfile) => void;
  isOnboardingComplete: boolean;
  completeOnboarding: (profile: UserProfile) => void;
  theme: Theme;
  toggleTheme: () => void;
  duaDisplaySettings: DuaDisplaySettings;
  updateDuaDisplaySettings: (settings: Partial<DuaDisplaySettings>) => void;
  notificationSettings: NotificationSettings;
  updateNotificationSettings: (settings: Partial<NotificationSettings>) => void;
  lastNotificationSent: LastNotificationSent;
  setLastNotificationSent: React.Dispatch<React.SetStateAction<LastNotificationSent>>;
  activeDuaId: string | null;
  setActiveDuaId: (id: string | null) => void;
  chatSessions: ChatSession[];
  activeChatSessionId: string | null;
  setActiveChatSessionId: (id: string | null) => void;
  startNewChat: () => void;
  deleteChatSession: (id: string) => void;
  addMessageToChat: (sessionId: string, message: ChatMessage) => void;
  updateChatTitle: (sessionId: string, title: string) => void;
  tutorialStatus: TutorialStatus;
  markTutorialAsSeen: (page: keyof TutorialStatus) => void;
  dhikrList: Dhikr[];
  tasbihState: TasbihState;
  selectDhikr: (id: string) => void;
  incrementCount: () => void;
  resetCount: () => void;
  addCustomDhikr: (text: string, target: number) => void;
  deleteCustomDhikr: (id: string) => void;
  userStats: UserStats;
  logDuaView: (duaId: string) => void;
  totalDhikrCount: number;
}

const AppContext = createContext<AppContextType | undefined>(undefined);

export const AppProvider = ({ children }: { children: ReactNode }) => {
  const [activePage, setActivePage] = useState<Page>(Page.Home);
  const [theme, setTheme] = useState<Theme>('light');
  const [activeDuaId, setActiveDuaId] = useState<string | null>(null);
  
  const [isOnboardingComplete, setIsOnboardingComplete] = useState<boolean>(() => {
    try {
      return window.localStorage.getItem('NurSaat:onboardingComplete') === 'true';
    } catch (error) {
      console.error("Error reading onboarding status from localStorage", error);
      return false;
    }
  });

  const [userProfile, setUserProfile] = useState<UserProfile | null>(() => {
    try {
      const item = window.localStorage.getItem('NurSaat:userProfile');
      return item ? JSON.parse(item) : null;
    } catch (error) {
      console.error("Error reading user profile from localStorage", error);
      return null;
    }
  });

  const [savedDuas, setSavedDuas] = useState<Dua[]>(() => {
    try {
      const item = window.localStorage.getItem('NurSaat:savedDuas');
      const parsed = item ? JSON.parse(item) : [];
      // Ensure we always return an array to prevent runtime errors.
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      console.error("Error reading saved duas from localStorage", error);
      // Clear corrupted data if parsing fails
      window.localStorage.removeItem('NurSaat:savedDuas');
      return [];
    }
  });

  const [duaDisplaySettings, setDuaDisplaySettings] = useState<DuaDisplaySettings>(() => {
    try {
        const item = window.localStorage.getItem('NurSaat:duaDisplaySettings');
        return item ? JSON.parse(item) : { showArabic: true, showTransliteration: true, showTranslation: true };
    } catch (error) {
        console.error("Error reading dua display settings from localStorage", error);
        return { showArabic: true, showTransliteration: true, showTranslation: true };
    }
  });
  
  const [notificationSettings, setNotificationSettings] = useState<NotificationSettings>(() => {
    try {
      const item = window.localStorage.getItem('NurSaat:notificationSettings');
      return item ? JSON.parse(item) : { enabled: false, morningTime: '07:00', eveningTime: '21:00' };
    } catch (error) {
      console.error("Error reading notification settings from localStorage", error);
      return { enabled: false, morningTime: '07:00', eveningTime: '21:00' };
    }
  });
  
  const [lastNotificationSent, setLastNotificationSent] = useState<LastNotificationSent>(() => {
    try {
      const item = window.localStorage.getItem('NurSaat:lastNotificationSent');
      return item ? item : null;
    } catch (error) {
      console.error("Error reading last notification sent from localStorage", error);
      return null;
    }
  });

  // Chat state
  const [chatSessions, setChatSessions] = useState<ChatSession[]>(() => {
    try {
      const item = window.localStorage.getItem('NurSaat:chatSessions');
      const parsed = item ? JSON.parse(item) : [];
      // Ensure we always return an array.
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      console.error("Error reading chat sessions from localStorage", error);
      window.localStorage.removeItem('NurSaat:chatSessions');
      return [];
    }
  });

  const [activeChatSessionId, setActiveChatSessionId] = useState<string | null>(() => {
    try {
        return window.localStorage.getItem('NurSaat:activeChatSessionId');
    } catch (error) {
        console.error("Error reading active chat session ID from localStorage", error);
        return null;
    }
  });

  const [tutorialStatus, setTutorialStatus] = useState<TutorialStatus>(() => {
    try {
      const item = window.localStorage.getItem('NurSaat:tutorialStatus');
      return item ? JSON.parse(item) : { home: false, library: false, assistant: false, profile: false };
    } catch (error) {
      console.error("Error reading tutorial status from localStorage", error);
      return { home: false, library: false, assistant: false, profile: false };
    }
  });

  // Tasbih state
  const [dhikrList, setDhikrList] = useState<Dhikr[]>(() => {
    try {
      const item = window.localStorage.getItem('NurSaat:dhikrList');
      if (!item) return defaultDhikrList;
      const parsed = JSON.parse(item);
      // Combine default and saved custom dhikr, ensuring items are valid objects
      const customDhikr = Array.isArray(parsed) 
        ? parsed.filter((d: any): d is Dhikr => d && typeof d === 'object' && d.isCustom) 
        : [];
      return [...defaultDhikrList, ...customDhikr];
    } catch (error) {
      console.error("Error reading dhikr list from localStorage, resetting.", error);
      window.localStorage.removeItem('NurSaat:dhikrList');
      return defaultDhikrList;
    }
  });

  const [tasbihState, setTasbihState] = useState<TasbihState>(() => {
    // This initializer function needs to know the full list of dhikrs to create a valid default state.
    // It runs before the `dhikrList` state is available, so we must compute it locally here.
    const currentDhikrList = (() => {
        try {
            const item = window.localStorage.getItem('NurSaat:dhikrList');
            if (!item) return defaultDhikrList;
            const parsed = JSON.parse(item);
            const customDhikr = Array.isArray(parsed) 
              ? parsed.filter((d: any): d is Dhikr => d && typeof d === 'object' && d.isCustom) 
              : [];
            return [...defaultDhikrList, ...customDhikr];
        } catch (error) {
            console.error("Error reading temporary dhikr list for tasbih state init.", error);
            return defaultDhikrList;
        }
    })();

    try {
        const item = window.localStorage.getItem('NurSaat:tasbihState');
        if (item) {
            const parsed = JSON.parse(item);
            // Validate the parsed object structure to prevent runtime errors
            if (parsed && typeof parsed === 'object' && parsed.counts && typeof parsed.counts === 'object' && typeof parsed.currentDhikrId === 'string') {
                
                // Ensure the currentDhikrId from storage is still valid
                if (!currentDhikrList.some(d => d.id === parsed.currentDhikrId)) {
                   parsed.currentDhikrId = currentDhikrList[0]?.id || '';
                }

                // Ensure counts exist for all dhikr (including newly added defaults in an update)
                currentDhikrList.forEach(d => {
                    if (parsed.counts[d.id] === undefined) {
                        parsed.counts[d.id] = 0;
                    }
                });
                
                return parsed as TasbihState;
            }
        }
    } catch (error) {
        console.error("Error reading tasbih state from localStorage, resetting.", error);
        window.localStorage.removeItem('NurSaat:tasbihState');
    }

    // Fallback to a safely generated default state
    const initialCounts: { [dhikrId: string]: number } = {};
    currentDhikrList.forEach(d => initialCounts[d.id] = 0);
    return {
      currentDhikrId: currentDhikrList[0]?.id || '',
      counts: initialCounts,
    };
  });
  
  // User Stats state
  const [userStats, setUserStats] = useState<UserStats>(() => {
    try {
        const item = window.localStorage.getItem('NurSaat:userStats');
        const defaultStats = { streak: 0, lastActiveDate: null, duaViewCounts: {} };
        if (item) {
            const parsed = JSON.parse(item);
            // Basic validation to prevent crashes from malformed data
            if (typeof parsed.streak === 'number' && typeof parsed.duaViewCounts === 'object') {
                return { ...defaultStats, ...parsed };
            }
        }
        return defaultStats;
    } catch (error) {
        console.error("Error reading user stats from localStorage", error);
        return { streak: 0, lastActiveDate: null, duaViewCounts: {} };
    }
  });

  useEffect(() => {
    const today = new Date();
    const todayStr = today.toISOString().split('T')[0];

    if (userStats.lastActiveDate === todayStr) {
        return;
    }

    const yesterday = new Date(today);
    yesterday.setDate(today.getDate() - 1);
    const yesterdayStr = yesterday.toISOString().split('T')[0];

    let newStreak = 1;
    if (userStats.lastActiveDate === yesterdayStr) {
        newStreak = userStats.streak + 1;
    }

    setUserStats(prev => ({
        ...prev,
        streak: newStreak,
        lastActiveDate: todayStr,
    }));
  }, []);

  useEffect(() => {
    try {
      window.localStorage.setItem('NurSaat:userStats', JSON.stringify(userStats));
    } catch (error) {
      console.error("Error writing user stats to localStorage", error);
    }
  }, [userStats]);

  useEffect(() => {
    const savedTheme = window.localStorage.getItem('NurSaat:theme') as Theme | null;
    if (savedTheme) {
        setTheme(savedTheme);
    } else if (window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches) {
        setTheme('light');
    }
  }, []);

  useEffect(() => {
    const root = window.document.documentElement;
    if (theme === 'light') {
        root.classList.remove('dark');
    } else {
        root.classList.add('dark');
    }
    try {
        window.localStorage.setItem('NurSaat:theme', theme);
    } catch (error) {
        console.error("Error writing theme to localStorage", error);
    }
  }, [theme]);

  useEffect(() => {
    if (userProfile) {
      try {
        localStorage.setItem('NurSaat:userProfile', JSON.stringify(userProfile));
      } catch (error) {
         console.error("Error writing user profile to localStorage", error);
      }
    }
  }, [userProfile]);

  useEffect(() => {
    try {
      window.localStorage.setItem('NurSaat:savedDuas', JSON.stringify(savedDuas));
    } catch (error) {
      console.error("Error writing saved duas to localStorage", error);
    }
  }, [savedDuas]);

  useEffect(() => {
    try {
        window.localStorage.setItem('NurSaat:duaDisplaySettings', JSON.stringify(duaDisplaySettings));
    } catch (error) {
        console.error("Error writing dua display settings to localStorage", error);
    }
  }, [duaDisplaySettings]);

  useEffect(() => {
    try {
      window.localStorage.setItem('NurSaat:notificationSettings', JSON.stringify(notificationSettings));
    } catch (error) {
      console.error("Error writing notification settings to localStorage", error);
    }
  }, [notificationSettings]);

  useEffect(() => {
    try {
      if (lastNotificationSent) {
        window.localStorage.setItem('NurSaat:lastNotificationSent', lastNotificationSent);
      } else {
        window.localStorage.removeItem('NurSaat:lastNotificationSent');
      }
    } catch (error) {
      console.error("Error writing last notification sent to localStorage", error);
    }
  }, [lastNotificationSent]);

  useEffect(() => {
    try {
        window.localStorage.setItem('NurSaat:chatSessions', JSON.stringify(chatSessions));
    } catch (error) {
        console.error("Error writing chat sessions to localStorage", error);
    }
  }, [chatSessions]);

  useEffect(() => {
    try {
        if (activeChatSessionId) {
            window.localStorage.setItem('NurSaat:activeChatSessionId', activeChatSessionId);
        } else {
            window.localStorage.removeItem('NurSaat:activeChatSessionId');
        }
    } catch (error) {
        console.error("Error writing active chat session ID to localStorage", error);
    }
  }, [activeChatSessionId]);

  useEffect(() => {
    try {
      window.localStorage.setItem('NurSaat:tutorialStatus', JSON.stringify(tutorialStatus));
    } catch (error) {
      console.error("Error writing tutorial status to localStorage", error);
    }
  }, [tutorialStatus]);

  // Tasbih useEffects
  useEffect(() => {
    try {
      const customDhikr = dhikrList.filter(d => d.isCustom);
      window.localStorage.setItem('NurSaat:dhikrList', JSON.stringify(customDhikr));
    } catch (error) {
      console.error("Error writing dhikr list to localStorage", error);
    }
  }, [dhikrList]);

  useEffect(() => {
    try {
      window.localStorage.setItem('NurSaat:tasbihState', JSON.stringify(tasbihState));
    } catch (error) {
      console.error("Error writing tasbih state to localStorage", error);
    }
  }, [tasbihState]);

  const toggleTheme = () => {
    setTheme(prevTheme => prevTheme === 'light' ? 'dark' : 'light');
  };

  const updateUserProfile = (profile: UserProfile) => {
    setUserProfile(profile);
  };
  
  const completeOnboarding = (profile: UserProfile) => {
    setUserProfile(profile);
    setIsOnboardingComplete(true);
    try {
        window.localStorage.setItem('NurSaat:userProfile', JSON.stringify(profile));
        window.localStorage.setItem('NurSaat:onboardingComplete', 'true');
    } catch (error) {
        console.error("Error completing onboarding in localStorage", error);
    }
  };
  
  const saveDua = (dua: Dua) => {
    if (!savedDuas.some(d => d.id === dua.id)) {
        setSavedDuas(prevDuas => [...prevDuas, dua]);
    }
  };

  const unsaveDua = (duaId: string) => {
    setSavedDuas(prevDuas => prevDuas.filter(d => d.id !== duaId));
  };
  
  const isDuaSaved = (duaId: string): boolean => {
    return savedDuas.some(d => d.id === duaId);
  };

  const updateDuaDisplaySettings = (settings: Partial<DuaDisplaySettings>) => {
    setDuaDisplaySettings(prev => ({ ...prev, ...settings }));
  };

  const updateNotificationSettings = (settings: Partial<NotificationSettings>) => {
    setNotificationSettings(prev => ({ ...prev, ...settings }));
  };
  
  // Chat functions
  const startNewChat = () => {
    const newChat: ChatSession = {
        id: `chat-${Date.now()}`,
        title: 'Жаңа чат',
        messages: [],
        createdAt: Date.now(),
    };
    setChatSessions(prev => [newChat, ...prev]);
    setActiveChatSessionId(newChat.id);
  };

  const deleteChatSession = (id: string) => {
    setChatSessions(prev => prev.filter(s => s.id !== id));
    if (activeChatSessionId === id) {
        const remainingChats = chatSessions.filter(s => s.id !== id);
        setActiveChatSessionId(remainingChats.length > 0 ? remainingChats[0].id : null);
    }
  };
  
  const addMessageToChat = (sessionId: string, message: ChatMessage) => {
    setChatSessions(prev =>
      prev.map(session =>
        session.id === sessionId
          ? { ...session, messages: [...session.messages, message] }
          : session
      )
    );
  };
  
  const updateChatTitle = (sessionId: string, title: string) => {
    setChatSessions(prev =>
      prev.map(session =>
        session.id === sessionId ? { ...session, title } : session
      )
    );
  };

  const markTutorialAsSeen = (page: keyof TutorialStatus) => {
    setTutorialStatus(prev => ({ ...prev, [page]: true }));
  };

  // Tasbih functions
  const selectDhikr = (id: string) => {
    setTasbihState(prev => ({ ...prev, currentDhikrId: id }));
  };

  const incrementCount = () => {
    setTasbihState(prev => {
      const currentId = prev.currentDhikrId;
      const currentCount = prev.counts[currentId] || 0;
      const newCount = currentCount + 1;
      return {
        ...prev,
        counts: { ...prev.counts, [currentId]: newCount },
      };
    });
  };

  const resetCount = () => {
    setTasbihState(prev => {
      const currentId = prev.currentDhikrId;
      return {
        ...prev,
        counts: { ...prev.counts, [currentId]: 0 },
      };
    });
  };

  const addCustomDhikr = (text: string, target: number) => {
    const newDhikr: Dhikr = {
      id: `custom-${Date.now()}`,
      text,
      target,
      isCustom: true,
    };
    setDhikrList(prev => [...prev, newDhikr]);
    setTasbihState(prev => ({
      ...prev,
      counts: { ...prev.counts, [newDhikr.id]: 0 },
    }));
    // Optionally, select the new dhikr right away
    selectDhikr(newDhikr.id);
  };

  const deleteCustomDhikr = (id: string) => {
    setDhikrList(prev => prev.filter(d => d.id !== id));
    setTasbihState(prev => {
      const newCounts = { ...prev.counts };
      delete newCounts[id];
      const newCurrentDhikrId = prev.currentDhikrId === id ? defaultDhikrList[0].id : prev.currentDhikrId;
      return {
        counts: newCounts,
        currentDhikrId: newCurrentDhikrId,
      };
    });
  };
  
  // Stats functions
  const logDuaView = (duaId: string) => {
    setUserStats(prev => ({
        ...prev,
        duaViewCounts: {
            ...prev.duaViewCounts,
            [duaId]: (prev.duaViewCounts[duaId] || 0) + 1,
        }
    }));
  };
  
  const totalDhikrCount = useMemo(() => {
    return Object.values(tasbihState.counts).reduce((sum, count) => sum + count, 0);
  }, [tasbihState.counts]);

  const value = {
    activePage,
    setActivePage,
    allDuas: duas,
    savedDuas,
    saveDua,
    unsaveDua,
    isDuaSaved,
    userProfile,
    updateUserProfile,
    isOnboardingComplete,
    completeOnboarding,
    theme,
    toggleTheme,
    duaDisplaySettings,
    updateDuaDisplaySettings,
    notificationSettings,
    updateNotificationSettings,
    lastNotificationSent,
    setLastNotificationSent,
    activeDuaId,
    setActiveDuaId,
    chatSessions,
    activeChatSessionId,
    setActiveChatSessionId,
    startNewChat,
    deleteChatSession,
    addMessageToChat,
    updateChatTitle,
    tutorialStatus,
    markTutorialAsSeen,
    dhikrList,
    tasbihState,
    selectDhikr,
    incrementCount,
    resetCount,
    addCustomDhikr,
    deleteCustomDhikr,
    userStats,
    logDuaView,
    totalDhikrCount,
  };

  return <AppContext.Provider value={value}>{children}</AppContext.Provider>;
};

export const useAppContext = (): AppContextType => {
  const context = useContext(AppContext);
  if (context === undefined) {
    throw new Error('useAppContext must be used within an AppProvider');
  }
  return context;
};