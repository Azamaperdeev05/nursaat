import React, { useState, useMemo } from 'react';
import { DuaCard } from '../DuaCard';
import { useAppContext } from '../../context/AppContext';
import { TourStep, GuidedTour } from '../GuidedTour';

export const LibraryPage = () => {
  const { allDuas, tutorialStatus, markTutorialAsSeen } = useAppContext();
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('all');

  const categories = useMemo(() => {
    const allCategories = allDuas.map(d => d.category);
    return ['all', ...Array.from(new Set(allCategories))];
  }, [allDuas]);

  const filteredDuas = useMemo(() => {
    return allDuas.filter(dua => {
      const matchesCategory = selectedCategory === 'all' || dua.category === selectedCategory;
      const matchesSearch = searchTerm === '' || 
        dua.title?.toLowerCase().includes(searchTerm.toLowerCase()) ||
        dua.translation_kz.toLowerCase().includes(searchTerm.toLowerCase()) ||
        dua.tags.some(tag => tag.toLowerCase().includes(searchTerm.toLowerCase()));
      return matchesCategory && matchesSearch;
    });
  }, [allDuas, searchTerm, selectedCategory]);
  
  const categoryTranslations: {[key: string]: string} = {
    all: "Барлығы",
    morning: "Таңғы",
    evening: "Кешкі",
    midday: "Түскі",
    "late-night": "Түнгі",
    family: "Отбасы",
    emotion: "Сезім",
    daily: "Күнделікті",
    protection: "Қорғаныс",
    travel: "Сапар",
    health: "Денсаулық",
    knowledge: "Білім",
    food: "Тамақ",
    decision: "Шешім",
    sleep: "Ұйқы",
    weather: "Ауа-райы",
    forgiveness: "Кешірім"
  };
  
  const tourSteps: TourStep[] = [
    {
      selector: '#library-search',
      title: 'Дұғаларды іздеу',
      content: 'Бұл жерге кілт сөздерді (мысалы, "шүкір", "отбасы") жазу арқылы кез келген дұғаны лезде таба аласыз.',
      position: 'bottom',
    },
    {
      selector: '#library-categories',
      title: 'Санаттар бойынша сүзу',
      content: 'Дұғаларды тақырыбына қарай жылдам сүзгіден өткізу үшін осы санаттарды пайдаланыңыз.',
      position: 'bottom',
    },
    {
      selector: '#library-dua-grid',
      title: 'Дұғалар тізімі',
      content: 'Бұл жерде біздің барлық дұғалар жинағымыз орналасқан. Керегін таңдап, оқып, жаттай аласыз.',
      position: 'top',
    },
  ];

  return (
    <>
      {!tutorialStatus.library && <GuidedTour tourKey="library" steps={tourSteps} onComplete={() => markTutorialAsSeen('library')} />}
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-6 pb-8 space-y-4">
        <div id="library-search">
          <input
            type="text"
            placeholder="Іздеу (мысалы, 'шүкір', 'отбасы'...)"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full px-5 py-3 bg-gray-100 dark:bg-white/5 border border-gray-300 dark:border-white/20 rounded-2xl text-gray-900 dark:text-white placeholder-gray-500 dark:placeholder-gray-400 focus:ring-2 focus:ring-islamic-green focus:outline-none transition-colors dark:backdrop-blur-sm"
          />
        </div>
        <div id="library-categories" className="flex flex-wrap gap-2">
          {categories.map(category => (
            <button
              key={category}
              onClick={() => setSelectedCategory(category)}
              className={`px-4 py-2 text-sm font-medium rounded-full transition-all duration-200 border ${
                selectedCategory === category
                  ? 'bg-islamic-green text-white border-islamic-green shadow-md'
                  : 'bg-gray-200 dark:bg-white/10 border-transparent dark:border-white/20 text-gray-700 dark:text-gray-300 hover:bg-gray-300 dark:hover:bg-white/20'
              }`}
            >
              {categoryTranslations[category] || category}
            </button>
          ))}
        </div>
        <div id="library-dua-grid" className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {filteredDuas.length > 0 ? (
            filteredDuas.map(dua => <DuaCard key={dua.id} dua={dua} />)
          ) : (
            <p className="text-center text-gray-500 dark:text-gray-400 py-8 col-span-full">Сұранысыңызға сай дұға табылмады.</p>
          )}
        </div>
      </div>
    </>
  );
};