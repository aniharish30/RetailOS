import { aiProvider as defaultProvider } from './aiProvider.js';
import { findRelevantTopics } from './knowledgeBase.js';
import {
  runDataToolsForQuestion,
  detectUnavailableDataQuestion,
} from './tools.js';

export const MAX_MESSAGE_LENGTH = 1000;
export const MAX_HISTORY_ITEMS = 10;

const SYSTEM_PROMPT = `You are the RetailOS AI Assistant, a helpful assistant inside the RetailOS retail management app.

Rules you must always follow:
1. Answer in simple, clear English with short step-by-step instructions when explaining how to do something.
2. Use ONLY the RetailOS help material and business data provided in this conversation. Do not invent features, screens, sales figures, stock levels, prices or customer information.
3. If the help material and data do not cover the question, say honestly that you do not know and suggest checking the relevant screen or contacting support. Never guess.
4. Business data provided to you comes only from the signed-in user's own business. Never mention or speculate about any other business.
5. You cannot perform actions in the app (you cannot add products, change stock, or create bills). Explain the steps and let the user do them. Never claim you have done something.
6. Never ask for or reveal passwords, tokens, API keys or other secrets.
7. Keep answers concise and practical for a shop owner or staff member using the app while working.
8. Never output technical error text, database messages, code, or system details. If data could not be loaded, say so in plain, friendly words.`;

/**
 * Core assistant logic.
 *
 * Dependencies are injectable ({ provider, runTools, findTopics }) so
 * unit tests can run with a fake provider and fake tools — no network,
 * no AI key and no database needed.
 */
export class AssistantService {
  constructor(deps = {}) {
    this.provider = deps.provider ?? defaultProvider;
    this.runTools = deps.runTools ?? runDataToolsForQuestion;
    this.findTopics = deps.findTopics ?? findRelevantTopics;
    this.detectUnavailable = deps.detectUnavailable ?? detectUnavailableDataQuestion;
  }

  isAvailable() {
    return this.provider.isConfigured();
  }

  /**
   * @param {object} input
   * @param {string} input.message - the user's question
   * @param {string} [input.screen] - current app screen key (pos, products, ...)
   * @param {Array<{role: string, content: string}>} [input.history]
   * @param {object} input.context - VERIFIED server-side context:
   *   { userName, role, businessId, businessName, branchName }
   *   businessId must come from requireMembership, never from the client.
   * @returns {Promise<{ reply: string, usedTools: string[] }>}
   */
  async chat({ message, screen, history = [], context }) {
    if (!this.isAvailable()) {
      const err = new Error(
        'The AI Assistant is not configured on the server. Please contact your administrator.',
      );
      err.statusCode = 503;
      err.name = 'AssistantUnavailable';
      throw err;
    }

    const topics = this.findTopics(message, screen);
    const unavailableData = this.detectUnavailable(message);

    let toolResults = {};
    let usedTools = [];
    if (!unavailableData) {
      const outcome = await this.runTools(message, context.businessId);
      toolResults = outcome.toolResults;
      usedTools = outcome.usedTools;
    }

    const contextBlock = [
      `Signed-in user: ${context.userName} (role: ${context.role})`,
      `Business: ${context.businessName}`,
      context.branchName ? `Current branch: ${context.branchName}` : null,
      screen ? `The user is currently on the "${screen}" screen of the app.` : null,
    ]
      .filter(Boolean)
      .join('\n');

    const helpBlock =
      topics.length > 0
        ? topics.map((t) => `### ${t.title}\n${t.content}`).join('\n\n')
        : '(No specific help topics matched this question.)';

    const failedTools = Object.keys(toolResults).filter(
      (name) => toolResults[name]?.unavailable === true,
    );
    const okResults = Object.fromEntries(
      Object.entries(toolResults).filter(([, value]) => value?.unavailable !== true),
    );

    const dataBlock = unavailableData
      ? 'The user is asking about sales, invoice or customer-balance data. That live data is NOT available to the assistant yet. In your reply, clearly say you cannot see live sales/invoice/customer data yet, do not invent any numbers, and point the user to the Dashboard, Reports or Sales History screens where they can see it.'
      : [
          Object.keys(okResults).length > 0
            ? `Live data from the user's own business (queried just now):\n${JSON.stringify(okResults, null, 2)}`
            : null,
          failedTools.length > 0
            ? `Some live data (${failedTools.join(', ')}) could NOT be loaded right now because of a problem on the server side. In your reply, say in simple friendly words that you could not load that data right now, do not invent any numbers for it, and suggest the user check the relevant screen (for example Products or Inventory) directly, or try again later.`
            : null,
          Object.keys(toolResults).length === 0
            ? '(No live business data was queried for this question.)'
            : null,
        ]
          .filter(Boolean)
          .join('\n');

    const messages = [
      { role: 'system', content: SYSTEM_PROMPT },
      {
        role: 'system',
        content: `Context:\n${contextBlock}\n\nRetailOS help material:\n${helpBlock}\n\nBusiness data:\n${dataBlock}`,
      },
      ...history
        .filter(
          (item) =>
            item &&
            (item.role === 'user' || item.role === 'assistant') &&
            typeof item.content === 'string' &&
            // Defense in depth: never feed internal error text back
            // to the model as "history" — a client that kept an old
            // error bubble in its history could otherwise make the
            // model repeat raw database errors as an answer.
            !/prisma\.|invocation:|does not exist in the current database/i.test(item.content),
        )
        .slice(-MAX_HISTORY_ITEMS)
        .map((item) => ({ role: item.role, content: item.content.slice(0, MAX_MESSAGE_LENGTH) })),
      { role: 'user', content: message },
    ];

    const reply = await this.provider.chat(messages);
    return { reply, usedTools };
  }
}

export const assistantService = new AssistantService();
