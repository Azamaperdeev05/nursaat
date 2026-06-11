
import React, { useState, useEffect, useRef } from 'react';
import { Dua, ChatMessage } from '../../services/types';
import { getChatResponse } from '../../services/geminiService';
import { DuaCard } from '../DuaCard';
import { Spinner } from '../Spinner';
import { SparklesIcon } from '../icons/SparklesIcon';
import { useAppContext } from '../../context/AppContext';
import { HistoryIcon } from '../icons/HistoryIcon';
import { XIcon } from '../icons/XIcon';
import { PlusIcon } from '../icons/PlusIcon';
import { TrashIcon } from '../icons/TrashIcon';
import { SendIcon } from '../icons/SendIcon';
import { TourStep, GuidedTour } from '../GuidedTour';

const ChatHistoryPanel = ({ isOpen, onClose }: { isOpen: boolean, onClose: () => void }) => {
    const { chatSessions, activeChatSessionId, setActiveChatSessionId, startNewChat, deleteChatSession } = useAppContext();
    const sortedSessions = [...chatSessions].sort((a, b) => b.createdAt - a.createdAt);

    const handleSelectChat = (id: string) => {
        setActiveChatSessionId(id);
        onClose();
    };
    
    const handleStartNew = () => {
        startNewChat();
        onClose();
    };

    return (
        <div className={`fixed inset-0 z-40 transform transition-transform duration-300 ease-in-out ${isOpen ? 'translate-x-0' : '-translate-x-full'}`}>
            <div className="absolute inset-0 bg-black/30" onClick={onClose}></div>
            <div className="relative w-full max-w-sm h-full bg-gray-100 dark:bg-gray-900 shadow-xl flex flex-col">
                <div className="flex justify-between items-center p-4 border-b border-gray-200 dark:border-white/10">
                    <h2 className="text-lg font-bold">Чаттар тарихы</h2>
                    <button onClick={onClose} className="p-2 rounded-full hover:bg-gray-200 dark:hover:bg-white/10">
                        <XIcon className="w-6 h-6" />
                    </button>
                </div>
                <div className="p-4">
                    <button id="assistant-new-chat-btn" onClick={handleStartNew} className="w-full flex items-center justify-center gap-2 bg-islamic-green text-white font-bold py-3 px-5 rounded-xl hover:bg-opacity-90 transition-all shadow-lg shadow-islamic-green/20">
                        <PlusIcon className="w-5 h-5" />
                        Жаңа чат бастау
                    </button>
                </div>
                <div className="flex-1 overflow-y-auto">
                    {sortedSessions.length > 0 ? (
                        <ul className="space-y-1 p-2">
                            {sortedSessions.map(session => (
                                <li key={session.id} className={`rounded-lg transition-colors ${activeChatSessionId === session.id ? 'bg-islamic-green/20' : 'hover:bg-gray-200 dark:hover:bg-white/10'}`}>
                                    <div className="flex items-center gap-2">
                                        <button onClick={() => handleSelectChat(session.id)} className="flex-1 text-left p-3">
                                            <p className="font-semibold truncate">{session.title}</p>
                                            <p className="text-xs text-gray-500 dark:text-gray-400">{new Date(session.createdAt).toLocaleString('kk-KZ')}</p>
                                        </button>
                                        <button onClick={() => deleteChatSession(session.id)} className="p-3 text-gray-500 hover:text-red-500">
                                            <TrashIcon className="w-5 h-5" />
                                        </button>
                                    </div>
                                </li>
                            ))}
                        </ul>
                    ) : (
                        <p className="text-center text-gray-500 p-8">Тарих бос.</p>
                    )}
                </div>
            </div>
        </div>
    );
};

interface ChatFormProps {
    userInput: string;
    setUserInput: (value: string) => void;
    isLoading: boolean;
    onSubmit: (e: React.FormEvent) => Promise<void>;
}

const ChatForm: React.FC<ChatFormProps> = ({ userInput, setUserInput, isLoading, onSubmit }) => (
    <div className="max-w-3xl mx-auto">
        <form onSubmit={onSubmit}>
            <div className="relative flex items-center w-full bg-gray-100 dark:bg-gray-800/80 dark:backdrop-blur-sm rounded-full border border-gray-200 dark:border-white/20 focus-within:ring-2 focus-within:ring-islamic-green transition-all shadow-sm">
                <input
                    type="text"
                    value={userInput}
                    onChange={(e) => setUserInput(e.target.value)}
                    placeholder={isLoading ? "AI жауап дайындап жатыр..." : "Хабарлама жазыңыз..."}
                    className="flex-grow h-12 bg-transparent pl-6 pr-14 text-gray-900 dark:text-white placeholder-gray-500 dark:placeholder-gray-400 focus:outline-none disabled:opacity-50"
                    disabled={isLoading}
                />
                <button 
                    type="submit" 
                    disabled={isLoading || !userInput.trim()}
                    className="absolute right-2 top-1/2 -translate-y-1/2 w-10 h-10 bg-islamic-green text-white rounded-full hover:bg-opacity-90 transition-all disabled:bg-gray-400 dark:disabled:bg-gray-600 disabled:cursor-not-allowed flex items-center justify-center shadow-lg shadow-islamic-green/20"
                    aria-label="Жіберу"
                >
                   {isLoading ? <div className="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin"></div> : <SendIcon className="w-5 h-5" />}
                </button>
            </div>
        </form>
    </div>
);

export const AssistantPage = () => {
    const { userProfile, chatSessions, activeChatSessionId, startNewChat, addMessageToChat, updateChatTitle, tutorialStatus, markTutorialAsSeen } = useAppContext();
    const [userInput, setUserInput] = useState('');
    const [isLoading, setIsLoading] = useState(false);
    const [isHistoryPanelOpen, setIsHistoryPanelOpen] = useState(false);
    const scrollRef = useRef<HTMLDivElement>(null);

    const activeChat = chatSessions.find(s => s.id === activeChatSessionId);
    const hasMessages = !!activeChat?.messages?.length;
    
    const tourSteps: TourStep[] = [
      {
        selector: '#assistant-history-btn',
        title: 'Чаттар тарихы',
        content: 'AI көмекшісімен болған бұрынғы сұхбаттарыңызды осы жерден көре аласыз.',
        position: 'bottom',
      },
      {
        selector: '#assistant-chat-form',
        title: 'Сұраныс жолы',
        content: 'Өзіңіздің жағдайыңызды немесе көңіл-күйіңізді сипаттаңыз, біздің AI сізге ең сәйкес дұғаны тауып береді.',
        position: 'top',
      },
      {
        selector: '#assistant-new-chat-btn',
        title: 'Жаңа чат',
        content: 'AI көмекшімен кез келген уақытта жаңа сұхбат бастай аласыз.',
        position: 'right',
        action: () => {
          setIsHistoryPanelOpen(true);
        }
      },
    ];

    const scrollToBottom = () => {
        scrollRef.current?.scrollTo({ top: scrollRef.current.scrollHeight, behavior: 'smooth' });
    };

    useEffect(() => {
        if (!activeChatSessionId && chatSessions.length === 0) {
            startNewChat();
        }
    }, [activeChatSessionId, chatSessions, startNewChat]);

    useEffect(() => {
        if(hasMessages) {
            scrollToBottom();
        }
    }, [activeChat?.messages, hasMessages]);

    useEffect(() => {
        const visualViewport = window.visualViewport;
        if (!visualViewport) return;

        const handleResize = () => {
            if (hasMessages) scrollToBottom();
        };
        visualViewport.addEventListener('resize', handleResize);
        return () => visualViewport.removeEventListener('resize', handleResize);
    }, [hasMessages]);

    const handleSendMessage = async (prompt: string) => {
        if (!prompt.trim() || !activeChat || isLoading) return;

        setIsLoading(true);
        const userMessage: ChatMessage = {
            id: `msg-${Date.now()}`,
            role: 'user',
            content: prompt,
            timestamp: Date.now(),
        };
        addMessageToChat(activeChat.id, userMessage);
        
        if (activeChat.messages.length === 0) { // First message becomes title
            updateChatTitle(activeChat.id, prompt);
        }

        const history = activeChat.messages;
        const result = await getChatResponse(history, prompt, userProfile);

        let aiMessage: ChatMessage;
        if (result.error) {
            aiMessage = {
                id: `msg-${Date.now()}-error`,
                role: 'error',
                content: result.error,
                timestamp: Date.now(),
            };
        } else {
            aiMessage = {
                id: `ai-${Date.now()}`,
                role: 'model',
                content: {
                    id: `ai-dua-${Date.now()}`,
                    category: 'ai',
                    tags: ['AI', 'жеке'],
                    ...result
                },
                timestamp: Date.now(),
            };
        }
        addMessageToChat(activeChat.id, aiMessage);
        setIsLoading(false);
    };

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault();
        await handleSendMessage(userInput);
        setUserInput('');
    };

    const renderMessageContent = (message: ChatMessage) => {
        if (message.role === 'error') {
            return <p className="text-red-500">{message.content as string}</p>;
        }
        if (message.role === 'user') {
            return <p>{message.content as string}</p>;
        }
        if (message.role === 'model') {
            const dua = message.content as Partial<Dua>;
            return (
                <div className="space-y-4">
                    <DuaCard dua={{...dua, explanation: undefined}} />
                    {dua.explanation && (
                         <div className="p-4 bg-teal-50 dark:bg-white/5 border border-teal-200 dark:border-islamic-green/30 rounded-2xl">
                            <div className="flex items-center gap-3 mb-2">
                                <SparklesIcon className="w-5 h-5 text-islamic-green flex-shrink-0" />
                                <h4 className="font-semibold text-teal-900 dark:text-white">Дұғаның мәні мен артықшылығы</h4>
                            </div>
                            <p className="text-teal-800 dark:text-gray-300 whitespace-pre-wrap break-words leading-relaxed text-sm">
                                {dua.explanation}
                            </p>
                        </div>
                    )}
                </div>
            )
        }
        return null;
    };

    if (!activeChat) {
        return (
            <div className="flex flex-col items-center justify-center h-full text-center p-4">
                 <Spinner />
                 <p className="mt-4 text-gray-500">Чат жүктелуде...</p>
            </div>
        )
    }

    return (
        <div 
            className="h-full flex flex-col bg-gray-100 dark:bg-gray-900/50"
            style={{ paddingBottom: 'calc(var(--bottom-nav-h, 72px) + 1rem)' }}
        >
            {!tutorialStatus.assistant && <GuidedTour tourKey="assistant" steps={tourSteps} onComplete={() => { markTutorialAsSeen('assistant'); setIsHistoryPanelOpen(false); }} />}
            <ChatHistoryPanel isOpen={isHistoryPanelOpen} onClose={() => setIsHistoryPanelOpen(false)} />
            
            <header className="flex items-center justify-between p-3 border-b border-gray-200 dark:border-white/10 bg-white dark:bg-black/80 dark:backdrop-blur-lg flex-shrink-0 h-[var(--header-assistant-h)]">
                 <button id="assistant-history-btn" onClick={() => setIsHistoryPanelOpen(true)} className="flex items-center gap-2 p-2 rounded-lg hover:bg-gray-100 dark:hover:bg-white/10">
                    <HistoryIcon className="w-6 h-6" />
                    <span className="font-semibold">Тарих</span>
                </button>
                <h1 className="text-lg font-bold truncate px-4">{activeChat.title}</h1>
                <div className="w-[88px]"></div>
            </header>

            {hasMessages ? (
                 <>
                    <main ref={scrollRef} className="flex-1 overflow-y-auto p-4 space-y-6">
                        {activeChat.messages.map(message => (
                             <div key={message.id} className={`flex ${message.role === 'user' ? 'justify-end' : 'justify-start'}`}>
                                <div className={`max-w-xl w-full p-4 rounded-2xl shadow-sm ${message.role === 'user' ? 'bg-islamic-green text-white rounded-br-none' : 'bg-white dark:bg-white/10 text-gray-800 dark:text-gray-200 rounded-bl-none'}`}>
                                    {renderMessageContent(message)}
                                </div>
                            </div>
                        ))}
                        {isLoading && (
                            <div className="flex justify-start">
                                 <div className="max-w-xl w-full p-4 rounded-2xl shadow-sm bg-white dark:bg-white/10 rounded-bl-none">
                                    <Spinner />
                                </div>
                            </div>
                        )}
                    </main>

                    <footer 
                        className="p-4 bg-transparent flex-shrink-0"
                        style={{ paddingBottom: 'env(safe-area-inset-bottom, 0px)' }}
                    >
                        <div id="assistant-chat-form">
                           <ChatForm userInput={userInput} setUserInput={setUserInput} isLoading={isLoading} onSubmit={handleSubmit} />
                        </div>
                    </footer>
                </>
            ) : (
                <main className="flex-1 flex flex-col items-center justify-center p-4">
                    <div className="flex-grow flex flex-col items-center justify-center text-center">
                        <div className="animate-fade-in">
                            <SparklesIcon className="mx-auto h-12 w-12 text-islamic-green" />
                            <h2 className="text-xl font-bold text-gray-900 dark:text-white mt-4">AI Көмекші</h2>
                            <p className="text-gray-600 dark:text-gray-400 mt-2 max-w-sm">
                                Көңіл-күйіңізді немесе жағдайыңызды сипаттаңыз, мен сізге сәйкес дұғаны ұсынамын.
                            </p>
                        </div>
                    </div>
                     <div className="w-full flex-shrink-0 py-4" id="assistant-chat-form" style={{ paddingBottom: 'env(safe-area-inset-bottom, 0px)' }}>
                        <ChatForm userInput={userInput} setUserInput={setUserInput} isLoading={isLoading} onSubmit={handleSubmit} />
                    </div>
                </main>
            )}

        </div>
    );
};
