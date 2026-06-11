import React, { useState } from 'react';
import { useAppContext } from '../context/AppContext';
import { UserProfile, Gender } from '../services/types';

const TOTAL_STEPS = 6;

const OnboardingButton = ({ onClick, children, disabled = false }: { onClick: () => void; children: React.ReactNode, disabled?: boolean }) => (
    <button
        onClick={onClick}
        disabled={disabled}
        className="w-full bg-islamic-green text-white font-bold py-4 px-5 rounded-2xl hover:bg-opacity-90 transition-all disabled:bg-islamic-green/50 disabled:cursor-not-allowed shadow-lg shadow-islamic-green/20"
    >
        {children}
    </button>
);

const ProgressBar = ({ currentStep }: { currentStep: number }) => (
    <div className="w-full bg-gray-200 dark:bg-gray-700 rounded-full h-1.5 mb-8">
        <div 
            className="bg-islamic-green h-1.5 rounded-full transition-all duration-500 ease-in-out"
            style={{ width: `${(currentStep / TOTAL_STEPS) * 100}%` }}
        ></div>
    </div>
);

const WelcomeStep = ({ onNext, isTransitioning }: { onNext: () => void; isTransitioning: boolean; }) => (
    <div className="text-center animate-fade-in">
        <img src="https://iili.io/FpNSBzF.png" alt="NurSaat Logo" className="w-24 h-24 mx-auto mb-6" />
        <h1 className="text-4xl font-bold text-gray-900 dark:text-white mb-4">NurSaat-қа қош келдіңіз!</h1>
        <p className="text-gray-600 dark:text-gray-300 text-lg mb-8 max-w-sm">
            Бұл – сізге арнап жасалған дұға серігі. Жеке дұғаларыңызды, уақытқа сай еске салуды, әр күнге ерекше дұғаларды ұсынамыз.
        </p>
        <OnboardingButton onClick={onNext} disabled={isTransitioning}>Бастайық</OnboardingButton>
    </div>
);

const NameStep = ({ onNext, isTransitioning }: { onNext: (name: string) => void; isTransitioning: boolean; }) => {
    const [name, setName] = useState('');
    return (
        <div className="w-full max-w-sm text-center animate-slide-in">
            <h2 className="text-3xl font-bold text-gray-900 dark:text-white mb-2">Атыңыз кім?</h2>
            <p className="text-gray-500 dark:text-gray-400 mb-8">Сәлемдесуді жекелендіру үшін.</p>
            <input
                type="text"
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="Есіміңізді жазыңыз"
                className="w-full text-center text-xl mb-8 px-4 py-3 bg-transparent border-b-2 border-gray-300 dark:border-white/30 focus:border-islamic-green text-gray-900 dark:text-white placeholder-gray-500 dark:placeholder-gray-400 focus:outline-none transition-colors"
                autoFocus
                disabled={isTransitioning}
            />
            <OnboardingButton onClick={() => onNext(name)} disabled={!name.trim() || isTransitioning}>Келесі</OnboardingButton>
        </div>
    );
};

const AgeStep = ({ onNext, isTransitioning }: { onNext: (age: number) => void; isTransitioning: boolean; }) => {
    const [age, setAge] = useState('');
    return (
         <div className="w-full max-w-sm text-center animate-slide-in">
            <h2 className="text-3xl font-bold text-gray-900 dark:text-white mb-2">Жасыңыз қаншада?</h2>
            <p className="text-gray-500 dark:text-gray-400 mb-8">Мазмұнды жасыңызға сәйкестендіруге көмектеседі.</p>
            <input
                type="number"
                value={age}
                onChange={(e) => setAge(e.target.value)}
                placeholder="Мысалы: 25"
                className="w-full text-center text-xl mb-8 px-4 py-3 bg-transparent border-b-2 border-gray-300 dark:border-white/30 focus:border-islamic-green text-gray-900 dark:text-white placeholder-gray-500 dark:placeholder-gray-400 focus:outline-none transition-colors [appearance:textfield] [&::-webkit-outer-spin-button]:appearance-none [&::-webkit-inner-spin-button]:appearance-none"
                autoFocus
                disabled={isTransitioning}
            />
            <OnboardingButton onClick={() => onNext(parseInt(age, 10))} disabled={!age || parseInt(age, 10) <= 0 || isTransitioning}>Келесі</OnboardingButton>
        </div>
    );
};

const GenderStep = ({ onNext, isTransitioning }: { onNext: (gender: Gender) => void; isTransitioning: boolean; }) => {
    const options: { value: Gender; label: string }[] = [
        { value: 'male', label: 'Ер' },
        { value: 'female', label: 'Әйел' },
        { value: 'other', label: 'Көрсетпеймін' },
    ];
    return (
        <div className="w-full max-w-sm text-center animate-slide-in">
            <h2 className="text-3xl font-bold text-gray-900 dark:text-white mb-8">Жынысыңызды таңдаңыз</h2>
            <div className="space-y-4">
                {options.map(option => (
                    <button key={option.value} onClick={() => onNext(option.value)} disabled={isTransitioning} className="w-full text-lg font-semibold text-gray-800 dark:text-white bg-gray-100 dark:bg-white/10 border-2 border-gray-200 dark:border-white/20 hover:border-islamic-green rounded-2xl py-4 transition-all disabled:opacity-50 disabled:cursor-not-allowed">
                        {option.label}
                    </button>
                ))}
            </div>
        </div>
    );
};

const GoalsStep = ({ onNext, isTransitioning }: { onNext: (goals: string[]) => void; isTransitioning: boolean; }) => {
    const [selectedGoals, setSelectedGoals] = useState<string[]>([]);
    const goals = [
        "Алламен байланысымды арттыру",
        "Қайғыда/қиындықта дұға табу",
        "Намазды тұрақты оқуға көмек",
        "Ұйқы алдында тыныштық табу",
        "Жан тыныштығы",
        "Жақындарым үшін дұға"
    ];

    const toggleGoal = (goal: string) => {
        setSelectedGoals(prev => 
            prev.includes(goal) ? prev.filter(g => g !== goal) : [...prev, goal]
        );
    };

    return (
        <div className="w-full max-w-sm text-center animate-slide-in">
            <h2 className="text-3xl font-bold text-gray-900 dark:text-white mb-2">Мақсатыңыз қандай?</h2>
            <p className="text-gray-500 dark:text-gray-400 mb-8">Бірнешеуін таңдауға болады. Бұл AI-ға жақсырақ кеңес беруге көмектеседі.</p>
            <div className="flex flex-wrap gap-3 justify-center mb-8">
                {goals.map(goal => {
                    const isSelected = selectedGoals.includes(goal);
                    return (
                        <button 
                            key={goal}
                            onClick={() => toggleGoal(goal)}
                            disabled={isTransitioning}
                            className={`px-4 py-2 text-sm font-medium rounded-full transition-all duration-200 border ${
                                isSelected
                                ? 'bg-islamic-green text-white border-islamic-green shadow-md'
                                : 'bg-gray-200 dark:bg-white/10 border-transparent dark:border-white/20 text-gray-700 dark:text-gray-300 hover:bg-gray-300 dark:hover:bg-white/20'
                            } disabled:opacity-50 disabled:cursor-not-allowed`}
                        >
                            {goal}
                        </button>
                    )
                })}
            </div>
            <OnboardingButton onClick={() => onNext(selectedGoals)} disabled={selectedGoals.length === 0 || isTransitioning}>Келесі</OnboardingButton>
        </div>
    );
};

const FinalStep = ({ onFinish, isTransitioning }: { onFinish: () => void; isTransitioning: boolean; }) => (
    <div className="text-center animate-fade-in">
        <img src="https://iili.io/FpNSBzF.png" alt="NurSaat Logo" className="w-24 h-24 mx-auto mb-6" />
        <h1 className="text-4xl font-bold text-gray-900 dark:text-white mb-4">Бәрі дайын!</h1>
        <p className="text-gray-600 dark:text-gray-300 text-lg mb-8 max-w-sm">
            Сіздің жеке рухани сапарыңыз басталуға дайын. Алла Тағала ниетіңізді қабыл етсін.
        </p>
        <OnboardingButton onClick={onFinish} disabled={isTransitioning}>Кеттік!</OnboardingButton>
    </div>
);

export const OnboardingFlow = () => {
    const { completeOnboarding } = useAppContext();
    const [step, setStep] = useState(1);
    const [formData, setFormData] = useState<Partial<UserProfile>>({});
    const [isExiting, setIsExiting] = useState(false);
    const [isTransitioning, setIsTransitioning] = useState(false);

    const handleNext = (data: any) => {
        if (isTransitioning) return;
        setIsTransitioning(true);
        setIsExiting(true);
        setTimeout(() => {
            setFormData(prev => ({ ...prev, ...data }));
            setStep(prev => prev + 1);
            setIsExiting(false);
            setIsTransitioning(false);
        }, 500);
    };
    
    const handleFinish = () => {
        if (isTransitioning) return;
        setIsTransitioning(true);
        completeOnboarding(formData as UserProfile);
    };

    const renderStep = () => {
        const animationClass = isExiting ? 'animate-slide-out' : 'animate-slide-in';
        
        switch (step) {
            case 1: return <WelcomeStep onNext={() => handleNext({})} isTransitioning={isTransitioning} />;
            case 2: return <div className={animationClass}><NameStep onNext={(name) => handleNext({ name })} isTransitioning={isTransitioning} /></div>;
            case 3: return <div className={animationClass}><AgeStep onNext={(age) => handleNext({ age })} isTransitioning={isTransitioning} /></div>;
            case 4: return <div className={animationClass}><GenderStep onNext={(gender) => handleNext({ gender })} isTransitioning={isTransitioning} /></div>;
            case 5: return <div className={animationClass}><GoalsStep onNext={(goals) => handleNext({ goals })} isTransitioning={isTransitioning} /></div>;
            case 6: return <div className={animationClass}><FinalStep onFinish={handleFinish} isTransitioning={isTransitioning} /></div>;
            default: return null;
        }
    };

    return (
        <div className="fixed inset-0 bg-gray-50 dark:bg-black flex flex-col items-center justify-center p-4 transition-colors duration-300">
             <div className="w-full max-w-sm">
                {step > 1 && <ProgressBar currentStep={step} />}
                {renderStep()}
             </div>
        </div>
    );
};
