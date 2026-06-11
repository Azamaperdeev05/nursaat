import React, { useState, useEffect, useLayoutEffect, useRef } from 'react';
import { XIcon } from './icons/XIcon';

export interface TourStep {
  selector: string;
  title: string;
  content: string;
  position?: 'top' | 'bottom' | 'left' | 'right';
  action?: () => void;
}

interface GuidedTourProps {
  steps: TourStep[];
  onComplete: () => void;
  tourKey: string;
}

interface Position {
  top: number;
  left: number;
  width: number;
  height: number;
}

interface TooltipPosition {
  top?: number;
  left?: number;
  bottom?: number;
  right?: number;
  transform?: string;
}

export const GuidedTour: React.FC<GuidedTourProps> = ({ steps, onComplete, tourKey }) => {
  const [currentStep, setCurrentStep] = useState(0);
  const [targetPosition, setTargetPosition] = useState<Position | null>(null);
  const [tooltipPosition, setTooltipPosition] = useState<TooltipPosition | null>(null);
  const [isVisible, setIsVisible] = useState(false);
  const tooltipRef = useRef<HTMLDivElement>(null);

  const step = steps[currentStep];

  const updatePosition = () => {
    if (!step) return;

    step.action?.();

    setTimeout(() => {
        const element = document.querySelector(step.selector);
        if (element) {
            element.scrollIntoView({ behavior: 'smooth', block: 'center', inline: 'center' });
            
            setTimeout(() => {
                const rect = element.getBoundingClientRect();
                setTargetPosition({
                    top: rect.top,
                    left: rect.left,
                    width: rect.width,
                    height: rect.height,
                });
                setIsVisible(true);
            }, 400);

        } else {
            console.warn(`Tutorial step ${currentStep}: Element with selector "${step.selector}" not found.`);
            goToNextStep();
        }
    }, step.action ? 100 : 0);
  };
  
  useEffect(() => {
    setIsVisible(false);
    const timer = setTimeout(updatePosition, 300);
    
    const handleResize = () => {
        setIsVisible(false);
        setTimeout(updatePosition, 200);
    };

    window.addEventListener('resize', handleResize);

    return () => {
        clearTimeout(timer);
        window.removeEventListener('resize', handleResize);
    };
  }, [currentStep, tourKey]);


  useLayoutEffect(() => {
    if (targetPosition && isVisible && tooltipRef.current) {
        const tooltipRect = tooltipRef.current.getBoundingClientRect();
        const position = step.position || 'bottom';
        const PADDING = 15;
        
        let newPos: TooltipPosition = {};
        
        switch (position) {
            case 'top':
                newPos = { top: targetPosition.top - tooltipRect.height - PADDING, left: targetPosition.left + targetPosition.width / 2, transform: 'translateX(-50%)' };
                break;
            case 'bottom':
                newPos = { top: targetPosition.top + targetPosition.height + PADDING, left: targetPosition.left + targetPosition.width / 2, transform: 'translateX(-50%)' };
                break;
            case 'left':
                newPos = { top: targetPosition.top + targetPosition.height / 2, left: targetPosition.left - tooltipRect.width - PADDING, transform: 'translateY(-50%)' };
                break;
            case 'right':
                newPos = { top: targetPosition.top + targetPosition.height / 2, left: targetPosition.left + targetPosition.width + PADDING, transform: 'translateY(-50%)' };
                break;
        }

        if(newPos.left && newPos.left < PADDING) newPos.left = PADDING;
        if(newPos.top && newPos.top < PADDING) newPos.top = PADDING;
        
        const rightEdge = (newPos.left || 0) + tooltipRect.width;
        if (rightEdge > window.innerWidth - PADDING) {
            newPos.left = window.innerWidth - tooltipRect.width - PADDING;
        }

        const bottomEdge = (newPos.top || 0) + tooltipRect.height;
        if (bottomEdge > window.innerHeight - PADDING) {
            newPos.top = window.innerHeight - tooltipRect.height - PADDING;
        }

        setTooltipPosition(newPos);
    }
  }, [targetPosition, isVisible, step.position]);

  const goToNextStep = () => {
    setIsVisible(false);
    setTimeout(() => {
        if (currentStep < steps.length - 1) {
            setCurrentStep(currentStep + 1);
        } else {
            onComplete();
        }
    }, 300);
  };

  const handleFinish = () => {
    setIsVisible(false);
    setTimeout(onComplete, 300);
  };

  if (!step) return null;

  const arrowPosition = step.position || 'bottom';
  const arrowOpposite = { top: 'bottom', bottom: 'top', left: 'right', right: 'left' }[arrowPosition];


  return (
    <div className="tutorial-overlay animate-fade-in">
        {targetPosition && isVisible && (
            <div
                className="tutorial-highlight-area"
                style={{ top: `${targetPosition.top - 5}px`, left: `${targetPosition.left - 5}px`, width: `${targetPosition.width + 10}px`, height: `${targetPosition.height + 10}px` }}
            />
        )}
        {tooltipPosition && (
             <div ref={tooltipRef} className={`tutorial-tooltip ${isVisible ? 'visible' : ''}`} style={tooltipPosition}>
                <div className={`tutorial-tooltip-arrow ${arrowOpposite}`} />
                <div className="flex justify-between items-start gap-4">
                    <h3 className="text-lg font-bold text-islamic-green mb-2">{step.title}</h3>
                    <button onClick={handleFinish} className="p-1 rounded-full text-gray-500 hover:bg-gray-200 dark:hover:bg-white/10" aria-label="Түсіндірмені жабу">
                        <XIcon className="w-5 h-5"/>
                    </button>
                </div>
                <p className="text-sm mb-4">{step.content}</p>
                <div className="flex justify-between items-center">
                    <span className="text-xs text-gray-500">{currentStep + 1} / {steps.length}</span>
                    <button onClick={goToNextStep} className="bg-islamic-green text-white font-bold py-2 px-4 rounded-lg hover:bg-opacity-90 transition-all text-sm">
                        {currentStep === steps.length - 1 ? 'Аяқтау' : 'Келесі'}
                    </button>
                </div>
            </div>
        )}
    </div>
  );
};
