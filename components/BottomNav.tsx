import React from 'react';
import { Page } from '../services/types';
import { useAppContext } from '../context/AppContext';
import { HomeIcon } from './icons/HomeIcon';
import { BookOpenIcon } from './icons/BookOpenIcon';
import { SparklesIcon } from './icons/SparklesIcon';
import { UserIcon } from './icons/UserIcon';
import { TasbihIcon } from './icons/TasbihIcon';

interface NavItemProps {
  page: Page;
  label: string;
  icon: React.ReactElement<{ className?: string }>;
}

export const BottomNav = () => {
  const { activePage, setActivePage } = useAppContext();

  const navItems: NavItemProps[] = [
    { page: Page.Home, label: 'Басты', icon: <HomeIcon /> },
    { page: Page.Library, label: 'Кітапхана', icon: <BookOpenIcon /> },
    { page: Page.Tasbih, label: 'Тасбих', icon: <TasbihIcon /> },
    { page: Page.Assistant, label: 'AI', icon: <SparklesIcon /> },
    { page: Page.Profile, label: 'Профиль', icon: <UserIcon /> },
  ];

  const NavButton = ({ page, label, icon }: NavItemProps) => {
    const isActive = activePage === page;
    return (
      <button
        onClick={() => setActivePage(page)}
        className={`flex flex-col items-center justify-center w-full md:w-auto md:py-2 pt-2 pb-1 transition-colors duration-200 relative ${
          isActive ? 'text-islamic-green' : 'text-gray-500 dark:text-gray-400 hover:text-black dark:hover:text-white'
        }`}
      >
        <div className="relative flex items-center justify-center w-16 h-8 mb-1">
            <div className={`absolute w-14 h-8 bg-islamic-green/10 dark:bg-islamic-green/20 rounded-full transition-opacity duration-300 ${isActive ? 'opacity-100' : 'opacity-0'}`}></div>
            <div className="z-10">
                {React.cloneElement(icon, { className: `w-6 h-6 transition-colors ${isActive ? 'text-islamic-green' : 'text-gray-500 dark:text-gray-400'}` })}
            </div>
        </div>
        <span className={`text-xs font-medium transition-colors ${isActive ? 'text-gray-900 dark:text-white' : 'text-gray-500 dark:text-gray-500'}`}>{label}</span>
      </button>
    );
  };

  return (
    <aside 
        id="bottom-nav"
        className="fixed bottom-0 left-0 right-0 z-20 shadow-[0_-5px_15px_-5px_rgba(0,0,0,0.07)] dark:shadow-[0_-5px_15px_-5px_rgba(255,255,255,0.05)] md:shadow-none md:left-0 md:top-0 md:h-screen md:w-20 md:right-auto"
    >
      <div 
          className="bg-white/80 dark:bg-black/60 backdrop-blur-xl border-t border-gray-200 dark:border-white/10 w-full md:h-full md:border-t-0 md:border-r"
          style={{ paddingBottom: 'env(safe-area-inset-bottom, 0px)' }}
        >
        <nav className="flex justify-around items-center md:h-full md:flex-col md:justify-start md:items-center md:py-8 md:gap-4">
          <a href="#" onClick={(e) => { e.preventDefault(); setActivePage(Page.Home); }} className="hidden md:block mb-6" aria-label="Басты бетке оралу">
            <img src="https://iili.io/FpNSBzF.png" alt="NurSaat Logo" className="h-12 w-12"/>
          </a>
          {navItems.map((item) => (
            <NavButton key={item.page} page={item.page} label={item.label} icon={item.icon} />
          ))}
        </nav>
      </div>
    </aside>
  );
};