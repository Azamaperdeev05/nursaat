import React, { useState, useEffect } from 'react';

export const Header = () => {
    const [currentTime, setCurrentTime] = useState(new Date());

    useEffect(() => {
        const timerId = setInterval(() => {
            setCurrentTime(new Date());
        }, 1000); // Update every second

        return () => {
            clearInterval(timerId); // Cleanup on unmount
        };
    }, []);

    const day = currentTime.toLocaleDateString('kk-KZ', { weekday: 'long' });
    const formattedDate = currentTime.toLocaleDateString('kk-KZ', { day: 'numeric', month: 'long' });
    const formattedTime = currentTime.toLocaleTimeString('kk-KZ', { hour: '2-digit', minute: '2-digit' });

    return (
        <header className="sticky top-0 z-20 bg-white/80 dark:bg-black/60 backdrop-blur-xl rounded-b-3xl shadow-lg shadow-black/5">
            <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 flex justify-between items-center">
                <img src="https://iili.io/FpNSBzF.png" alt="NurSaat Logo" className="h-10 w-10" />
                <div className="text-right">
                    <p className="text-sm text-gray-600 dark:text-gray-400 capitalize">{day}, {formattedDate}</p>
                    <p className="text-3xl font-bold text-black dark:text-white mt-1">{formattedTime}</p>
                </div>
            </div>
        </header>
    );
};