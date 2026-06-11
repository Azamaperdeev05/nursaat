
export interface Dua {
  id: string;
  category: string;
  title?: string;
  arabic: string;
  transliteration_kz: string;
  translation_kz: string;
  tags: string[];
  audio_url?: string;
  explanation?: string;
}

export enum Page {
  Home = 'Home',
  Library = 'Library',
  Tasbih = 'Tasbih',
  Assistant = 'Assistant',
  Profile = 'Profile',
}

export type Gender = 'male' | 'female' | 'other';

export interface UserProfile {
  name: string;
  age?: number;
  gender?: Gender;
  avatar?: string;
  goals?: string[];
}

export interface DuaDisplaySettings {
  showArabic: boolean;
  showTransliteration: boolean;
  showTranslation: boolean;
}

export interface NotificationSettings {
  enabled: boolean;
  morningTime: string; // HH:MM format
  eveningTime: string; // HH:MM format
}

export type LastNotificationSent = string | null;

export interface ChatMessage {
  id: string;
  role: 'user' | 'model' | 'error';
  content: string | Partial<Dua>;
  timestamp: number;
}

export interface ChatSession {
  id:string;
  title: string;
  messages: ChatMessage[];
  createdAt: number;
}

export interface TutorialStatus {
  home: boolean;
  library: boolean;
  assistant: boolean;
  profile: boolean;
}

export interface ReminderNotification {
  title: string;
  body: string;
}

export interface Dhikr {
  id: string;
  text: string;
  target: number;
  isCustom: boolean;
}

export interface TasbihState {
  currentDhikrId: string;
  counts: { [dhikrId: string]: number };
}

export interface UserStats {
  streak: number;
  lastActiveDate: string | null; // YYYY-MM-DD
  duaViewCounts: { [duaId: string]: number };
}