import React from 'react';

export const DuaCardSkeleton: React.FC = () => {
  return (
    <div className="bg-white dark:bg-white/10 rounded-2xl p-6 border border-gray-200 dark:border-white/20 shadow-sm w-full animate-pulse">
      <div className="h-5 bg-gray-300 dark:bg-white/15 rounded-md w-3/4 mb-6"></div>
      <div className="space-y-3">
        <div className="h-4 bg-gray-300 dark:bg-white/15 rounded-md"></div>
        <div className="h-4 bg-gray-300 dark:bg-white/15 rounded-md w-5/6"></div>
      </div>
      <div className="space-y-2 mt-6">
        <div className="h-3 bg-gray-200 dark:bg-white/10 rounded-md w-full"></div>
        <div className="h-3 bg-gray-200 dark:bg-white/10 rounded-md w-full"></div>
      </div>
    </div>
  );
};
