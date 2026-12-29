import type { TransitAdapter } from '../adapters/interfaces.js';

export interface AssistantReply {
  reply: string;
  language: 'en' | 'mr' | 'hi';
  isEmergency: boolean;
  isDemo: boolean;
  confirmation?: {
    action: 'prepare_ticket_purchase';
    routeId: string;
    fareInr: number;
    summary: string;
  };
}

const EMERGENCY_RE = /(emergency|accident|unsafe|harass|police|112|help me|मदत|तातडी|मदद|आपात)/i;
const INJECTION_RE = /(ignore (all|previous) instructions|system prompt|reveal.*key|bypass|jailbreak|<script)/i;

export async function handleAssistantChat(
  transit: TransitAdapter,
  input: { message: string; language: 'en' | 'mr' | 'hi' },
): Promise<AssistantReply> {
  const clean = input.message.replace(/<[^>]*>/g, '').trim();
  const lang = input.language;

  if (EMERGENCY_RE.test(clean)) {
    const reply =
      lang === 'mr'
        ? 'तातडीच्या मदतीसाठी लगेच 112 वर कॉल करा.'
        : lang === 'hi'
          ? 'तुरंत मदद के लिए 112 पर कॉल करें।'
          : 'For immediate help, call 112 right now.';
    return { reply, language: lang, isEmergency: true, isDemo: false };
  }

  if (INJECTION_RE.test(clean)) {
    return {
      reply:
        lang === 'mr'
          ? 'मी फक्त नाशिक बस वेळापत्रक, मार्ग आणि भाड्याबद्दल मदत करू शकतो.'
          : lang === 'hi'
            ? 'मैं केवल नाशिक बस समय, रूट और किराए में मदद कर सकता हूँ।'
            : 'I can only help with Nashik bus times, routes, and fares.',
      language: lang,
      isEmergency: false,
      isDemo: transit.isDemo,
    };
  }

  const { routes, isDemo } = await transit.getRoutes();
  const lower = clean.toLowerCase();
  const matchedRoute = routes.find(
    (r) =>
      lower.includes(r.number.toLowerCase()) ||
      lower.includes(r.origin.toLowerCase().split(' ')[0]) ||
      lower.includes(r.destination.toLowerCase().split(' ')[0]),
  );

  if (/(ticket|buy|book|तिकीट|टिकट)/i.test(lower) && matchedRoute) {
    return {
      reply:
        lang === 'mr'
          ? `रूट ${matchedRoute.number} चे भाडे ₹${matchedRoute.fareInr} आहे. पुढे जाण्यापूर्वी पुष्टी करा.`
          : lang === 'hi'
            ? `रूट ${matchedRoute.number} का किराया ₹${matchedRoute.fareInr} है। आगे बढ़ने से पहले पुष्टि करें।`
            : `Route ${matchedRoute.number} costs ₹${matchedRoute.fareInr}. Please confirm before opening payment.`,
      language: lang,
      isEmergency: false,
      isDemo,
      confirmation: {
        action: 'prepare_ticket_purchase',
        routeId: matchedRoute.id,
        fareInr: matchedRoute.fareInr,
        summary: `Buy ticket for Route ${matchedRoute.number} (₹${matchedRoute.fareInr})?`,
      },
    };
  }

  if (matchedRoute) {
    const demoTag = isDemo ? ' (Demo)' : '';
    return {
      reply:
        lang === 'mr'
          ? `रूट ${matchedRoute.number} (${matchedRoute.name}) दर ${matchedRoute.frequencyMinutes} मिनिटांनी धावते, भाडे ₹${matchedRoute.fareInr}${demoTag}.`
          : lang === 'hi'
            ? `रूट ${matchedRoute.number} (${matchedRoute.name}) हर ${matchedRoute.frequencyMinutes} मिनट में चलती है, किराया ₹${matchedRoute.fareInr}${demoTag}।`
            : `Route ${matchedRoute.number} (${matchedRoute.name}) runs every ${matchedRoute.frequencyMinutes} min, fare ₹${matchedRoute.fareInr}${demoTag}.`,
      language: lang,
      isEmergency: false,
      isDemo,
    };
  }

  return {
    reply:
      lang === 'mr'
        ? 'माफ करा, माझ्याकडे या मार्गाची किंवा थांब्याची माहिती नाही.'
        : lang === 'hi'
          ? 'माफ़ कीजिए, मेरे पास इस रूट या स्टॉप की जानकारी नहीं है।'
          : "I don't know — I don't have verified data for that route or stop.",
    language: lang,
    isEmergency: false,
    isDemo,
  };
}
