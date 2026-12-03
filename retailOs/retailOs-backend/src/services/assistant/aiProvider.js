import { config } from '../../config/env.js';

/**
 * AI provider abstraction for the RetailOS AI Assistant.
 *
 * The rest of the assistant code only talks to this interface:
 *
 *   provider.isConfigured() -> boolean
 *   provider.chat(messages) -> Promise<string>  // assistant reply text
 *
 * `messages` is an array of { role: 'system' | 'user' | 'assistant',
 * content: string }.
 *
 * The default implementation speaks the OpenAI-compatible chat
 * completions API over HTTPS using Node's built-in fetch — no SDK
 * dependency. Any provider exposing a compatible endpoint (OpenAI,
 * Azure OpenAI, OpenRouter, Together, a self-hosted model, ...) can be
 * used by changing AI_BASE_URL / AI_MODEL / AI_API_KEY. Providers with
 * a different API shape can be added as another implementation of this
 * interface without touching the assistant service.
 *
 * The API key lives only in server environment configuration. It is
 * never sent to the Flutter client and never logged.
 */
export class OpenAiCompatibleProvider {
  constructor({ apiKey, model, baseUrl, fetchImpl } = {}) {
    this.apiKey = apiKey ?? config.aiApiKey;
    this.model = model ?? config.aiModel;
    this.baseUrl = (baseUrl ?? config.aiBaseUrl).replace(/\/$/, '');
    this.fetchImpl = fetchImpl ?? globalThis.fetch;
  }

  isConfigured() {
    return typeof this.apiKey === 'string' && this.apiKey.length > 0;
  }

  async chat(messages) {
    if (!this.isConfigured()) {
      const err = new Error(
        'The AI Assistant is not configured on the server. Please contact your administrator.',
      );
      err.statusCode = 503;
      err.name = 'AssistantUnavailable';
      throw err;
    }

    let response;
    try {
      response = await this.fetchImpl(`${this.baseUrl}/chat/completions`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${this.apiKey}`,
        },
        body: JSON.stringify({
          model: this.model,
          messages,
          temperature: 0.3,
        }),
      });
    } catch (networkErr) {
      const err = new Error(
        'The AI Assistant is temporarily unavailable. Please try again in a moment.',
      );
      err.statusCode = 503;
      err.name = 'AssistantUnavailable';
      throw err;
    }

    if (!response.ok) {
      // Never forward the provider's raw error body: it can contain
      // provider-internal details. The status is enough for logs.
      console.error(
        `[ASSISTANT] Provider request failed with status ${response.status}`,
      );
      const err = new Error(
        'The AI Assistant is temporarily unavailable. Please try again in a moment.',
      );
      err.statusCode = 503;
      err.name = 'AssistantUnavailable';
      throw err;
    }

    const payload = await response.json();
    const reply = payload?.choices?.[0]?.message?.content;

    if (typeof reply !== 'string' || reply.trim().length === 0) {
      const err = new Error(
        'The AI Assistant returned an empty response. Please try again.',
      );
      err.statusCode = 502;
      err.name = 'AssistantBadResponse';
      throw err;
    }

    return reply.trim();
  }
}

/** Default provider instance built from environment configuration. */
export const aiProvider = new OpenAiCompatibleProvider();
