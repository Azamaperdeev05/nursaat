
import React, { useEffect } from 'react';
import { AppProvider, useAppContext } from './context/AppContext';
import { Page } from './services/types';
import { Header } from './components/Header';
import { BottomNav } from './components/BottomNav';
import { HomePage } from './components/pages/HomePage';
import { LibraryPage } from './components/pages/LibraryPage';
import { AssistantPage } from './components/pages/AssistantPage';
import { ProfilePage } from './components/pages/ProfilePage';
import { OnboardingFlow } from './components/OnboardingFlow';
import { reminderNotifications } from './data/notifications';
import { TasbihPage } from './components/pages/TasbihPage';

const PageRenderer: React.FC = () => {
  const { activePage } = useAppContext();

  switch (activePage) {
    case Page.Home:
      return <HomePage />;
    case Page.Library:
      return <LibraryPage />;
    case Page.Tasbih:
      return <TasbihPage />;
    case Page.Assistant:
      return <AssistantPage />;
    case Page.Profile:
      return <ProfilePage />;
    default:
      return <HomePage />;
  }
};

const AppContent: React.FC = () => {
  const { isOnboardingComplete, activePage, activeDuaId, setActiveDuaId, notificationSettings, lastNotificationSent, setLastNotificationSent, allDuas, setActivePage } = useAppContext();

  useEffect(() => {
    if (!notificationSettings.enabled || Notification.permission !== 'granted') {
        return;
    }

    const checkTimeAndNotify = () => {
        const now = new Date();
        const hour = now.getHours();
        const today = now.toISOString().split('T')[0]; // 'YYYY-MM-DD'
        
        // Check if a notification has already been sent today
        if (lastNotificationSent === today) {
            return;
        }

        // Check if the current time is within the desired window (e.g., 12:00 to 17:00)
        const isTimeToSend = hour >= 12 && hour < 17;

        if (isTimeToSend) {
            const randomNotification = reminderNotifications[Math.floor(Math.random() * reminderNotifications.length)];
            const notification = new Notification(randomNotification.title, { 
                body: randomNotification.body, 
                icon: 'https://iili.io/FpNSBzF.png', 
                tag: `nursaat-daily-reminder` 
            });

            notification.onclick = () => {
                setActivePage(Page.Library);
                window.focus();
            };

            // Mark that a notification was sent today
            setLastNotificationSent(today);
        }
    };
    
    // Check frequently to increase chance of firing while app is open, but only once per day logic is handled inside.
    const intervalId = setInterval(checkTimeAndNotify, 5 * 60 * 1000); // Check every 5 minutes
    
    // Initial check when the app loads
    checkTimeAndNotify(); 
    
    return () => clearInterval(intervalId);

  }, [notificationSettings.enabled, lastNotificationSent, setLastNotificationSent, setActivePage]);

  useEffect(() => {
    const nav = document.getElementById("bottom-nav");
    if (!nav) return;

    const setNavHeight = () => {
      // On desktop (md breakpoint is 768px), the nav is on the side, so bottom padding is not needed.
      const isDesktop = window.innerWidth >= 768;
      const navHeight = isDesktop ? 0 : nav.getBoundingClientRect().height;
      document.documentElement.style.setProperty('--bottom-nav-h', `${navHeight}px`);
    };

    const resizeObserver = new ResizeObserver(setNavHeight);
    resizeObserver.observe(nav);
    
    setNavHeight(); // Initial call

    // Also call on resize to catch viewport changes
    window.addEventListener('resize', setNavHeight);

    return () => {
      resizeObserver.disconnect();
      window.removeEventListener('resize', setNavHeight);
    };
  }, []);

  if (!isOnboardingComplete) {
    return <OnboardingFlow />;
  }

  const showHeader = activePage === Page.Home || activePage === Page.Library;
  const isAssistantOrTasbihPage = activePage === Page.Assistant || activePage === Page.Tasbih;

  return (
    <div 
        className="font-sans text-gray-800 dark:text-gray-200 h-full bg-gray-50 dark:bg-black relative transition-colors duration-300"
    >
      {activeDuaId && (
        <div 
          onClick={() => setActiveDuaId(null)}
          className="fixed inset-0 bg-black/30 backdrop-blur-sm z-30 transition-opacity duration-300 animate-fade-in"
          aria-hidden="true"
        />
      )}
      
      <BottomNav />
      <div className="md:pl-20 h-full flex flex-col">
        {showHeader && <Header />}
        <main 
          key={activePage} 
          className={`animate-fade-in flex-grow ${isAssistantOrTasbihPage ? 'overflow-hidden min-h-0' : 'main-content overflow-y-auto'}`}
        >
          <PageRenderer />
        </main>
      </div>
    </div>
  );
};


const App: React.FC = () => {
  return (
    <AppProvider>
      <AppContent />
    </AppProvider>
  );
};

export default App;