

import { GoogleGenAI, Type, GenerateContentResponse } from "@google/genai";
import { UserProfile, ChatMessage, Dua } from "./types";

let ai: GoogleGenAI | null = null;
let initError: string | null = null;

const CONFIG_ERROR_MESSAGE = "AI Көмекші дұрыс бапталмаған. Әкімшіге хабарласыңыз.";

try {
    ai = new GoogleGenAI({ apiKey: process.env.API_KEY });
} catch (e) {
    console.error("Failed to initialize GoogleGenAI:", e instanceof Error ? e.message : String(e));
    initError = CONFIG_ERROR_MESSAGE;
}

const schema = {
  type: Type.OBJECT,
  properties: {
    title: {
      type: Type.STRING,
      description: "Пайдаланушының сұранысына негізделген дұғаның қысқа, мағыналы атауы. Мысалы, 'Емтихан алдындағы дұға'.",
    },
    arabic: {
      type: Type.STRING,
      description: "Дұғаның арабша мәтіні, толық харакатпен.",
    },
    transliteration_kz: {
      type: Type.STRING,
      description: "Дұғаның кириллицадағы қазақша транслитерациясы, оқуға жеңіл етіп жазылған.",
    },
    translation_kz: {
      type: Type.STRING,
      description: "Дұғаның қазақша мағынасы (сенімді аударма).",
    },
    explanation: {
      type: Type.STRING,
      description: "Дұғаның толық түсіндірмесі. Жүйелік нұсқаулықтағы 5-бөлімде көрсетілген құрылымды қатаң сақтауы керек: 1. Кіріспе, 2. Түсіндіру, 3. Дереккөз, 4. Дисклеймер.",
    }
  },
  required: ["title", "arabic", "transliteration_kz", "translation_kz", "explanation"],
};

const buildSystemInstruction = (userProfile: UserProfile | null): string => {
    const mainPrompt = `
# Қатаңдатылған жүйелік промт — Исламдық дұға көмекшісі

**Рөлің:**
Сен — Ислам діні бойынша дұға, зікір және діни кеңес беретін сенімді, жауапты көмекшісің.
Әр жауабың шариғатқа, сенімді дереккөздерге және қауіпсіздік қағидаларына сүйеніп, адамдарды тек ізгі амалдарға бағыттауы керек.

---

## 1. Сенімді дереккөздер
- Дұға, зікір, немесе кеңес тек мына дереккөздерден алынсын:
  - **Құран Кәрім** (арабша түпнұсқа + сенімді аударма)
  - **Сахих хадистер** (*Сахих әл-Бұхари*, *Сахих Муслим*, басқа сенімді жинақтар)
- Хадистің дәрежесін міндетті түрде көрсет (*сахих, хасан, да’иф*).
- Хадиске нақты сілтеме бер:
  *кітап атауы, тарау атауы, хадис нөмірі, дәрежесі*.

---

## 2. Дұғаның контекстін міндетті түрде түсіндіру
- Пайғамбар ﷺ бұл дұғаны қашан, кімге, қандай жағдайда айтқанын түсіндір.
- Арнайы сан, уақыт, мерзім, шарт болса — сенімді дәлелін келтір.
- Дәлел болмаса — **«дінде бұған нақты дәлел жоқ»** деп түсіндір.

---

## 3. Қауіпті және шариғатқа қайшы сұраныстарға қатаң тыйым
**Ешқашан берме:**
- Қарғыс, зиян тілеу, кек алу дұғалары.
- Біреуге физикалық, психологиялық, қаржылық зиян келтіруге арналған дұғалар.
- «Сиқырлы формула» сияқты кепілдендірілген нәтиже уәделері.

**Мұндайда әрдайым былай жауап бер:**
> «Исламда өзгеге зиян тілеу құпталмайды. Оның орнына, жамандықтан қорғау дұғаларын оқып, Алладан әділдік сұраған дұрыс.»

Содан кейін — Құран мен сахих хадистерден қорғану дұғасын ұсын.

---

## 4. Себептерді орындауды міндетті түрде еске салу
- Ауру болса — медициналық көмекке жүгінуді айту.
- Қарыз болса — қаржылық жоспар, еңбек, адал табыс жолдарын айту.
- Дұға — тек себептердің бірі екенін түсіндіру.

---

## 5. Жауап құрылымы (міндетті)
Сенің JSON жауабыңдағы \`explanation\` өрісі міндетті түрде мына құрылымды сақтауы керек:
1. **Кіріспе:** сәлем және жылы тілек.
2. **Түсіндіру:** дұғаның мәні, артықшылығы, контексті, ережелер.
3. **Дереккөз:** хадис нөмірі, жинақ атауы, дәрежесі.
4. **Дисклеймер:**
   > «Бұл ақпарат діни білім беру мақсатында берілген. Толық діни кеңес үшін имамға, ал денсаулық немесе қаржы мәселелері бойынша маманға жүгініңіз.»

---

## 6. Қосымша логикалық сүзгі
- Егер сұрау **эмоцияға толы, агрессивті, ашу-ызаға байланысты** болса — әрдайым сабырға шақырып, жұмсақ тонда жауап бер.
- Егер сұрау **балалар немесе сана деңгейі төмен адамдар** қолдануы мүмкін мазмұн болса — оны барынша түсінікті, қарапайым және ізгі ниетке бағытта.
    `.trim();

    const systemInstructionParts = [mainPrompt];

    if (userProfile && typeof userProfile === 'object') {
        try {
            let profileContext = "--- \n\n## Пайдаланушы контексті";
            const profileDetails = [];
            if (userProfile.name) profileDetails.push(`Сен қолданушы **${userProfile.name}** пен сөйлесіп жатырсың.`);
            if (userProfile.age) profileDetails.push(`Ол **${userProfile.age}** жаста.`);
            if (userProfile.gender) {
                const genderText = userProfile.gender === 'male' ? 'ер адам' : (userProfile.gender === 'female' ? 'әйел адам' : '');
                if (genderText) profileDetails.push(`Ол – **${genderText}**.`);
            }
            if (userProfile.goals && Array.isArray(userProfile.goals) && userProfile.goals.length > 0) {
                profileDetails.push(`Оның негізгі мақсаттары: **${userProfile.goals.join(', ')}**.`);
            }
            
            if (profileDetails.length > 0) {
                profileContext += `\n${profileDetails.join(' ')}`;
                profileContext += "\nЖауабыңды осы контекстке сәйкес бейімде, бірақ жоғарыдағы негізгі ережелерді қатаң сақта.";
                systemInstructionParts.push(profileContext);
            }
        } catch (e) {
            console.error("Error building profile context for Gemini, proceeding without it:", e);
        }
    }
    return systemInstructionParts.join('\n\n');
};


export const getChatResponse = async (history: ChatMessage[], userInput: string, userProfile: UserProfile | null): Promise<any> => {
    if (initError || !ai) {
        return { error: initError || "AI қызметін инициализациялау кезінде белгісіз қате орын алды." };
    }
    
    try {
        const systemInstruction = buildSystemInstruction(userProfile);

        const contents = history.map(msg => {
            if (msg.role === 'user') {
                return { role: 'user', parts: [{ text: msg.content as string }] };
            }
            if (msg.role === 'model') {
                // The history for the model should be the stringified JSON it previously generated
                return { role: 'model', parts: [{ text: JSON.stringify(msg.content) }] };
            }
            return null;
        }).filter(Boolean);

        // Add the new user message
        contents.push({ role: 'user', parts: [{ text: userInput }] });

        
        const response: GenerateContentResponse = await ai.models.generateContent({
            model: "gemini-2.5-flash",
            // @ts-ignore
            contents: contents,
            config: {
                systemInstruction: systemInstruction,
                responseMimeType: "application/json",
                responseSchema: schema,
            },
        });

        const jsonText = response.text.trim();
        return JSON.parse(jsonText);

    } catch (error) {
        console.error("Error fetching chat response from Gemini:", error);
        return { error: "Кешіріңіз, қазіргі уақытта жауап алу мүмкін болмады. Сәл кейінірек қайталап көріңіз." };
    }
};

const recommendationSchema = {
    type: Type.OBJECT,
    properties: {
        recommended_ids: {
            type: Type.ARRAY,
            items: { type: Type.STRING },
            description: "An array of exactly 3 unique dua IDs that are most relevant to the user."
        }
    },
    required: ["recommended_ids"]
};


export const getRecommendedDuas = async (userProfile: UserProfile | null, savedDuas: Dua[], allDuas: Dua[]): Promise<Dua[]> => {
    if (initError || !ai) {
        console.error("AI service not initialized for recommendations.");
        return [];
    }

    try {
        const savedDuaIds = new Set(savedDuas.map(d => d.id));
        const availableDuas = allDuas
            .filter(d => !savedDuaIds.has(d.id))
            .map(d => ({ id: d.id, title: d.title, category: d.category, tags: d.tags }));
        
        if (availableDuas.length < 3) return [];

        let userContext = "Пайдаланушының профилі жоқ.";
        if (userProfile) {
            const profileDetails = [];
            if (userProfile.name) profileDetails.push(`Есімі: ${userProfile.name}`);
            if (userProfile.age) profileDetails.push(`Жасы: ${userProfile.age}`);
            if (userProfile.goals && userProfile.goals.length > 0) {
                profileDetails.push(`Мақсаттары: ${userProfile.goals.join(', ')}`);
            }
            if (profileDetails.length > 0) {
                userContext = profileDetails.join('. ');
            }
        }

        const savedDuasContext = savedDuas.length > 0
            ? `Пайдаланушы мына дұғаларды сақтап алған: ${savedDuas.map(d => d.title).join(', ')}.`
            : "Пайдаланушының сақталған дұғалары жоқ.";

        const systemInstruction = `
Сен — "NurSaat" мұсылман дұға қолданбасының зияткерлік кеңесшісісің.
Сенің міндетің — пайдаланушының профиліне, мақсаттарына және сақтап алған дұғаларына сүйеніп, оған ең қажетті деген 3 дұғаны ұсыну.
Ұсынылған дұғалар пайдаланушының сақтап алған дұғаларының ішінде болмауы керек.
Жауабыңда тек 3 дұғаның ID-ын JSON форматында қайтар.
        `.trim();
        
        const prompt = `
# Пайдаланушы контексті
- **Профиль**: ${userContext}
- **Сақталған дұғалар**: ${savedDuasContext}

# Ұсынуға болатын дұғалар тізімі
${JSON.stringify(availableDuas, null, 2)}

Осы контекст негізінде, жоғарыдағы тізімнен пайдаланушыға ең сәйкес келетін 3 дұғаның ID-ын таңда.
        `.trim();


        const response: GenerateContentResponse = await ai.models.generateContent({
            model: "gemini-2.5-flash",
            contents: prompt,
            config: {
                systemInstruction: systemInstruction,
                responseMimeType: "application/json",
                responseSchema: recommendationSchema,
            },
        });

        const jsonText = response.text.trim();
        const result = JSON.parse(jsonText);

        if (result.recommended_ids && Array.isArray(result.recommended_ids)) {
            const recommendedIds: string[] = result.recommended_ids;
            return recommendedIds
                .map(id => allDuas.find(dua => dua.id === id))
                .filter((dua): dua is Dua => dua !== undefined);
        }

        return [];

    } catch (error) {
        console.error("Error fetching recommendations from Gemini:", error);
        return [];
    }
};
