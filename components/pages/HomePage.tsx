import React, { useState, useEffect } from 'react';
import { DuaCard } from '../DuaCard';
import { useAppContext } from '../../context/AppContext';
import { Page, Dua } from '../../services/types';
import { TourStep, GuidedTour } from '../GuidedTour';
import { getRecommendedDuas } from '../../services/geminiService';
import { DuaCardSkeleton } from '../DuaCardSkeleton';

const HeartIcon = ({ className }: { className?: string }) => (
  <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" strokeWidth="1" strokeLinecap="round" strokeLinejoin="round" className={className}>
      <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
  </svg>
);

export const HomePage = () => {
  const { allDuas, userProfile, savedDuas, setActivePage, tutorialStatus, markTutorialAsSeen } = useAppContext();
  const [recommendedDuas, setRecommendedDuas] = useState<Dua[]>([]);
  const [isLoadingRecommendations, setIsLoadingRecommendations] = useState(true);

  useEffect(() => {
    const fetchRecommendations = async () => {
        setIsLoadingRecommendations(true);
        
        // First, try to load from session storage
        const cachedRecsRaw = sessionStorage.getItem('NurSaat:recommendedDuas');
        if (cachedRecsRaw) {
            try {
                const parsedRecs = JSON.parse(cachedRecsRaw);
                if (Array.isArray(parsedRecs)) {
                    setRecommendedDuas(parsedRecs);
                    setIsLoadingRecommendations(false);
                    return; // Successfully loaded from cache
                }
            } catch (e) {
                console.error("Could not parse cached recommendations, will fetch new ones.", e);
                // Clear corrupted item
                sessionStorage.removeItem('NurSaat:recommendedDuas');
            }
        }

        // If cache is not available or invalid, fetch from network
        try {
            await new Promise(res => setTimeout(res, 500)); 
            const recs = await getRecommendedDuas(userProfile, savedDuas, allDuas);
            
            if (recs && recs.length >= 3) {
                const finalRecs = recs.slice(0, 3);
                setRecommendedDuas(finalRecs);
                sessionStorage.setItem('NurSaat:recommendedDuas', JSON.stringify(finalRecs));
            } else {
                setRecommendedDuas([]);
            }
        } catch (error) {
            console.error("Failed to fetch recommendations:", error);
            setRecommendedDuas([]);
        } finally {
            setIsLoadingRecommendations(false);
        }
    };

    fetchRecommendations();
  }, [userProfile, savedDuas, allDuas]);

  const getGreeting = () => {
    const hour = new Date().getHours();
    if (hour < 12) return 'Қайырлы таң';
    if (hour < 18) return 'Қайырлы күн';
    return 'Қайырлы кеш';
  };

  const getTimeBasedDuaInfo = () => {
    const hour = new Date().getHours();
    
    // Late Night (2am - 4:59am)
    if (hour >= 2 && hour < 5) {
      return {
        title: "Тәһәжжуд уақытының дұғасы",
        dua: allDuas.find(d => d.category === 'late-night'),
        description: "Түннің бұл мезгілі – дұғалар қабыл болатын ерекше сәт."
      };
    }
    // Morning (5am - 11:59am)
    if (hour >= 5 && hour < 12) {
      return {
        title: "Таңғы дұғаңыз",
        dua: allDuas.find(d => d.category === 'morning'),
        description: "Күніңізді Алланы еске алумен бастаңыз."
      };
    }
    // Midday (12pm - 5:59pm)
    if (hour >= 12 && hour < 18) {
      return {
        title: "Күндізгі береке дұғасы",
        dua: allDuas.find(d => d.category === 'midday'),
        description: "Істеріңізге сәттілік пен жақсылық тілейміз."
      };
    }
    // Evening (6pm - 9:59pm)
    if (hour >= 18 && hour < 22) {
      return {
        title: "Кешкі дұғаңыз",
        dua: allDuas.find(d => d.category === 'evening'),
        description: "Күніңізді шүкіршілікпен аяқтаңыз."
      };
    }
    // Night (10pm - 1:59am) which covers hours 22, 23, 0, 1
    return {
      title: "Ұйқы алдындағы дұға",
      dua: allDuas.find(d => d.id === 'sleep-2'), // Specific "before sleep" dua
      description: "Түніңіз тыныш, ұйқыңыз жайлы болсын."
    };
  };

  const { title: timeBasedTitle, dua: timeBasedDua, description: timeBasedDescription } = getTimeBasedDuaInfo();
  
  const importantDuas = [
    allDuas.find(d => d.category === 'family'),
    allDuas.find(d => d.id === 'forgiveness-1'), // Sayyidul Istighfar
    allDuas.find(d => d.id === 'protection-1'),
  ].filter(d => d !== undefined); // Filter out undefined if a dua is not found

  const tourSteps: TourStep[] = [
    {
      selector: 'header',
      title: 'Сәлемдесу',
      content: 'Бұл жерден сіз уақытқа байланысты сәлемдесуді және нақты уақытты көре аласыз.',
      position: 'bottom',
    },
    {
      selector: '#time-based-dua',
      title: 'Уақытқа сай дұға',
      content: 'Күннің әр мезгіліне сәйкес сіз үшін арнайы дұға дайындап қойдық.',
      position: 'bottom',
    },
    {
        selector: '#time-based-dua',
        title: 'Дұғамен жұмыс',
        content: 'Кез-келген дұғаны ұзақ басу арқылы оны бөлісуге, көшіруге немесе таңдаулыларға сақтауға болады.',
        position: 'bottom',
    },
    {
        selector: '#saved-duas-section',
        title: 'Таңдаулы дұғалар',
        content: 'Сіздің сақтап алған сүйікті дұғаларыңыз осы жерде жылдам қол жеткізу үшін көрсетіледі.',
        position: 'top',
    },
    {
        selector: '#bottom-nav nav',
        title: 'Навигация',
        content: 'Қосымшаның негізгі бөлімдері арасында ауысу үшін осы навигация панелін пайдаланыңыз.',
        position: 'top',
    }
  ];

  return (
    <>
      {!tutorialStatus.home && <GuidedTour tourKey="home" steps={tourSteps} onComplete={() => markTutorialAsSeen('home')} />}
      <div className="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 pb-8 space-y-8">
        {/* Greeting */}
        <section className="animate-fade-in pt-6">
          <h1 className="text-3xl font-bold text-gray-900 dark:text-white mb-2">{getGreeting()}, {userProfile?.name || 'Қонақ'}!</h1>
          <p className="text-lg text-gray-600 dark:text-gray-400">Алла Тағала тілектеріңізді қабыл етсін.</p>
        </section>

        {/* Time Based Dua */}
        {timeBasedDua && (
          <section id="time-based-dua" className="animate-fade-in" style={{ animationDelay: '100ms' }}>
            <h2 className="text-2xl font-bold text-gray-900 dark:text-white mb-2">{timeBasedTitle}</h2>
            <p className="text-gray-600 dark:text-gray-400 mb-4">{timeBasedDescription}</p>
            <DuaCard dua={timeBasedDua} />
          </section>
        )}

        {/* Recommended Duas Section */}
        {(isLoadingRecommendations || recommendedDuas.length > 0) && (
            <section id="recommended-duas" className="animate-fade-in" style={{ animationDelay: '200ms' }}>
                <h2 className="text-2xl font-bold text-gray-900 dark:text-white mb-4">Сізге ұсынылған дұғалар</h2>
                {isLoadingRecommendations ? (
                    <div className="space-y-4">
                        <DuaCardSkeleton />
                        <DuaCardSkeleton />
                        <DuaCardSkeleton />
                    </div>
                ) : (
                    <div className="space-y-4">
                        {recommendedDuas.map((dua, index) => (
                            <div key={`rec-${dua.id}`} className="animate-fade-in" style={{ animationDelay: `${index * 100}ms`}}>
                                <DuaCard dua={dua} />
                            </div>
                        ))}
                    </div>
                )}
            </section>
        )}

        {/* Important Duas */}
        {importantDuas.length > 0 && (
          <section className="animate-fade-in" style={{ animationDelay: '300ms' }}>
            <h2 className="text-2xl font-bold text-gray-900 dark:text-white mb-4">Маңызды дұғалар</h2>
            <div className="space-y-4">
              {importantDuas.map((dua, index) => (
                dua && <div key={dua.id} className="animate-fade-in" style={{ animationDelay: `${index * 100}ms`}}>
                    <DuaCard dua={dua} />
                </div>
              ))}
            </div>
          </section>
        )}


        {/* Saved Duas */}
        <section id="saved-duas-section" className="animate-fade-in" style={{ animationDelay: '400ms' }}>
          <div className="flex justify-between items-center mb-4">
              <h2 className="text-2xl font-bold text-gray-900 dark:text-white">Таңдаулы дұғаларым</h2>
              {savedDuas.length > 3 && (
                  <button onClick={() => setActivePage(Page.Profile)} className="text-sm font-medium text-islamic-green hover:underline">
                      Барлығын көру
                  </button>
              )}
          </div>
          
          <div className="space-y-4">
            {savedDuas.length > 0 ? (
              savedDuas.slice(0, 3).map((dua, index) => ( // Show first 3
                <div key={dua.id} className="animate-fade-in" style={{ animationDelay: `${index * 100}ms`}}>
                  <DuaCard dua={dua} />
                </div>
              ))
            ) : (
              <div className="text-center text-gray-500 dark:text-gray-400 py-10 px-4 bg-gray-100 dark:bg-white/5 rounded-2xl border-2 border-dashed border-gray-300 dark:border-white/20">
                  <HeartIcon className="mx-auto w-10 h-10 text-gray-400 dark:text-gray-500 mb-4" />
                  <p className="font-semibold mb-2">Сақталған дұғалар тізімі бос</p>
                  <p className="text-sm">Жүрекше белгісін басып, ұнаған дұғаңызды осы жерге қосыңыз.</p>
              </div>
            )}
          </div>
        </section>
      </div>
    </>
  );
};