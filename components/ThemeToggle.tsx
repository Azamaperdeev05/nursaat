import React from 'react';
import { useAppContext } from '../context/AppContext';
import { SunIcon } from './icons/SunIcon';
import { MoonIcon } from './icons/MoonIcon';

export const ThemeToggle = () => {
  const { theme, toggleTheme } = useAppContext();
  const isDark = theme === 'dark';

  return (
    <label htmlFor="theme-toggle" className="relative inline-flex items-center cursor-pointer">
      <input
        type="checkbox"
        id="theme-toggle"
        className="sr-only peer"
        checked={isDark}
        onChange={toggleTheme}
        aria-label={`Switch to ${isDark ? 'light' : 'dark'} mode`}
      />
      <div className="w-16 h-9 bg-gray-200 dark:bg-gray-700 rounded-full peer-focus:outline-none peer-focus:ring-2 peer-focus:ring-offset-2 peer-focus:ring-offset-white dark:peer-focus:ring-offset-black peer-focus:ring-islamic-green transition-colors duration-300">
        <div
          className={`absolute top-[2px] left-[2px] w-8 h-8 rounded-full transition-all duration-300 ease-in-out shadow-sm flex items-center justify-center ${isDark ? 'translate-x-7 bg-gray-900' : 'bg-white'}`}
        >
          {isDark ? (
            <MoonIcon className="w-5 h-5 text-blue-300" />
          ) : (
            <SunIcon className="w-5 h-5 text-yellow-500" />
          )}
        </div>
      </div>
    </label>
  );
};
