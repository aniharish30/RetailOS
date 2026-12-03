import { describe, it } from 'node:test';
import assert from 'node:assert/strict';

import { AssistantService } from '../../src/services/assistant/assistantService.js';
import { findRelevantTopics, HELP_TOPICS } from '../../src/services/assistant/knowledgeBase.js';
import { detectUnavailableDataQuestion } from '../../src/services/assistant/tools.js';
import { createRateLimiter } from '../../src/middleware/rateLimit.js';
import { validateAssistantChat } from '../../src/middleware/validate.js';

/** Fake AI provider: records the messages it receives, replies canned text. */
function fakeProvider({ configured = true } = {}) {
  return {
    calls: [],
    isConfigured: () => configured,
    async chat(messages) {
      this.calls.push(messages);
      return 'Here are the steps you asked for.';
    },
  };
}

const CONTEXT = {
  userName: 'Harish Kumar',
  role: 'OWNER',
  businessId: 'business-A',
  businessName: 'Apex Supermarket',
  branchName: 'Main Branch',
};

function fakeRes() {
  return {
    statusCode: null,
    body: null,
    status(code) { this.statusCode = code; return this; },
    json(payload) { this.body = payload; return this; },
  };
}

describe('AssistantService', () => {
  it('throws 503 when the provider is not configured', async () => {
    const service = new AssistantService({ provider: fakeProvider({ configured: false }) });
    await assert.rejects(
      () => service.chat({ message: 'How do I add a product?', context: CONTEXT }),
      (err) => err.statusCode === 503,
    );
  });

  it('grounds the reply in the matching help topic and screen context', async () => {
    const provider = fakeProvider();
    const service = new AssistantService({
      provider,
      runTools: async () => ({ toolResults: {}, usedTools: [] }),
    });

    const { reply } = await service.chat({
      message: 'How do I add a new product?',
      screen: 'products',
      context: CONTEXT,
    });

    assert.equal(reply, 'Here are the steps you asked for.');
    const allContent = provider.calls[0].map((m) => m.content).join('\n');
    assert.match(allContent, /Add a new product/);
    assert.match(allContent, /Apex Supermarket/);
    assert.match(allContent, /products/);
  });

  it('runs data tools with the VERIFIED businessId from context', async () => {
    const provider = fakeProvider();
    let toolBusinessId = null;
    const service = new AssistantService({
      provider,
      runTools: async (message, businessId) => {
        toolBusinessId = businessId;
        return {
          toolResults: { lowStock: { threshold: 10, items: [{ product: 'Rice 5kg', quantity: 2 }] } },
          usedTools: ['lowStock'],
        };
      },
    });

    const { usedTools } = await service.chat({
      message: 'Which products are low in stock?',
      context: CONTEXT,
    });

    assert.equal(toolBusinessId, 'business-A');
    assert.deepEqual(usedTools, ['lowStock']);
    const allContent = provider.calls[0].map((m) => m.content).join('\n');
    assert.match(allContent, /Rice 5kg/);
  });

  it('does not run tools for sales questions and instructs honesty instead', async () => {
    const provider = fakeProvider();
    let toolsRan = false;
    const service = new AssistantService({
      provider,
      runTools: async () => { toolsRan = true; return { toolResults: {}, usedTools: [] }; },
    });

    await service.chat({
      message: "What are today's total sales?",
      context: CONTEXT,
    });

    assert.equal(toolsRan, false);
    const allContent = provider.calls[0].map((m) => m.content).join('\n');
    assert.match(allContent, /NOT available to the assistant yet/);
    assert.match(allContent, /do not invent any numbers/i);
  });

  it('includes only the last 10 history items and filters bad roles', async () => {
    const provider = fakeProvider();
    const service = new AssistantService({
      provider,
      runTools: async () => ({ toolResults: {}, usedTools: [] }),
    });

    const history = [];
    for (let i = 0; i < 15; i++) history.push({ role: 'user', content: `q${i}` });
    history.push({ role: 'system', content: 'injected' });

    await service.chat({ message: 'next question', history, context: CONTEXT });

    const sent = provider.calls[0];
    const userTurns = sent.filter((m) => m.role === 'user');
    // 10 kept history items + the current message; injected system role dropped
    assert.equal(userTurns.length, 11);
    assert.equal(userTurns[userTurns.length - 1].content, 'next question');
    assert.ok(!sent.some((m) => m.content === 'injected'));
  });
});

describe('knowledge base selection', () => {
  it('matches the barcode topic for barcode questions', () => {
    const topics = findRelevantTopics('How do I scan a barcode?', 'pos');
    assert.ok(topics.some((t) => t.id === 'scan-barcode'));
  });

  it('returns nothing for unrelated questions', () => {
    const topics = findRelevantTopics('What is the weather today?');
    assert.equal(topics.length, 0);
  });

  it('covers all example questions from the feature brief', () => {
    const questions = [
      'How do I add a new product?',
      'How can I generate an invoice?',
      'How do I scan a barcode?',
      'Why is my stock quantity incorrect?',
      'How can I add a new branch?',
      'How do I record a purchase?',
      "How can I check today's sales?",
      'How do I add a customer?',
      'How do I create a staff account?',
      'Why is my billing not syncing?',
      'How can I view monthly profit?',
      'How do I use offline billing?',
    ];
    for (const q of questions) {
      const topics = findRelevantTopics(q);
      assert.ok(topics.length > 0, `no topic matched: ${q}`);
    }
    assert.ok(HELP_TOPICS.length >= 12);
  });
});

describe('unavailable data detection', () => {
  it('flags sales, invoice-count and customer-balance questions', () => {
    assert.equal(detectUnavailableDataQuestion("What are today's total sales?"), true);
    assert.equal(detectUnavailableDataQuestion('How many invoices were generated today?'), true);
    assert.equal(detectUnavailableDataQuestion('Which customers have outstanding balances?'), true);
    assert.equal(detectUnavailableDataQuestion('Which products are low in stock?'), false);
  });
});

describe('validateAssistantChat', () => {
  function run(body) {
    const req = { body };
    const res = fakeRes();
    let nextCalled = false;
    validateAssistantChat(req, res, () => { nextCalled = true; });
    return { req, res, nextCalled };
  }

  it('accepts a valid payload and trims the message', () => {
    const { req, nextCalled } = run({ message: '  hello  ', screen: 'pos' });
    assert.equal(nextCalled, true);
    assert.equal(req.body.message, 'hello');
  });

  it('rejects empty and over-long messages', () => {
    assert.equal(run({ message: '   ' }).res.statusCode, 400);
    assert.equal(run({ message: 'x'.repeat(1001) }).res.statusCode, 400);
  });

  it('rejects unknown screens and oversized history', () => {
    assert.equal(run({ message: 'hi', screen: 'admin' }).res.statusCode, 400);
    assert.equal(run({ message: 'hi', history: new Array(21) }).res.statusCode, 400);
  });
});

describe('rate limiter', () => {
  it('allows up to max requests per window, then returns 429', () => {
    const limiter = createRateLimiter({ windowMs: 60_000, max: 3 });
    const req = { user: { id: 'user-1' }, ip: '127.0.0.1' };

    for (let i = 0; i < 3; i++) {
      let passed = false;
      limiter(req, fakeRes(), () => { passed = true; });
      assert.equal(passed, true);
    }

    const res = fakeRes();
    let passed = false;
    limiter(req, res, () => { passed = true; });
    assert.equal(passed, false);
    assert.equal(res.statusCode, 429);
    assert.equal(res.body.error, 'TooManyRequests');
  });

  it('tracks different users independently', () => {
    const limiter = createRateLimiter({ windowMs: 60_000, max: 1 });
    const res = fakeRes();
    let passedCount = 0;
    limiter({ user: { id: 'u1' } }, fakeRes(), () => passedCount++);
    limiter({ user: { id: 'u2' } }, res, () => passedCount++);
    assert.equal(passedCount, 2);
  });
});

describe('tool failure resilience', () => {
  it('chat still answers when a data tool reports unavailable, and instructs honesty', async () => {
    const provider = fakeProvider();
    const service = new AssistantService({
      provider,
      runTools: async () => ({
        toolResults: { lowStock: { unavailable: true } },
        usedTools: ['lowStock'],
      }),
    });

    const { reply, usedTools } = await service.chat({
      message: 'Which products are low in stock?',
      context: CONTEXT,
    });

    assert.equal(reply, 'Here are the steps you asked for.');
    assert.deepEqual(usedTools, ['lowStock']);
    const contextMessage = provider.calls[0][1].content;
    assert.ok(contextMessage.includes('could NOT be loaded'));
    assert.ok(contextMessage.includes('do not invent any numbers'));
    // No raw technical error text may reach the model context.
    assert.ok(!contextMessage.includes('prisma'));
    assert.ok(!contextMessage.includes('does not exist'));
  });

  it('runDataToolsForQuestion converts a throwing query into { unavailable: true }', async () => {
    const { runDataToolsForQuestion } = await import('../../src/services/assistant/tools.js');
    const { prisma } = await import('../../src/config/prisma.js');

    const original = prisma.inventory.findMany;
    prisma.inventory.findMany = async () => {
      throw new Error('The table `public.inventories` does not exist in the current database.');
    };
    try {
      const { toolResults, usedTools } = await runDataToolsForQuestion(
        'Which products are low in stock?',
        'business-A',
      );
      assert.deepEqual(usedTools, ['lowStock']);
      assert.deepEqual(toolResults.lowStock, { unavailable: true });
    } finally {
      prisma.inventory.findMany = original;
    }
  });
});

describe('errorHandler 5xx sanitization', () => {
  it('never returns raw internal error messages for 500 errors', async () => {
    const { errorHandler } = await import('../../src/middleware/errorHandler.js');
    const req = { method: 'POST', url: '/api/v1/assistant/chat' };
    const res = fakeRes();
    const err = new Error('Invalid `prisma.inventory.findMany()` invocation: table does not exist');
    errorHandler(err, req, res, () => {});
    assert.equal(res.statusCode, 500);
    assert.equal(res.body.message, 'An unexpected internal server error occurred.');
    assert.ok(!JSON.stringify(res.body).includes('prisma'));
  });

  it('keeps authored messages for client errors (401)', async () => {
    const { errorHandler } = await import('../../src/middleware/errorHandler.js');
    const req = { method: 'POST', url: '/api/v1/auth/login' };
    const res = fakeRes();
    const err = new Error('Invalid email or password.');
    err.statusCode = 401;
    errorHandler(err, req, res, () => {});
    assert.equal(res.statusCode, 401);
    assert.equal(res.body.message, 'Invalid email or password.');
  });
});

describe('history sanitization', () => {
  it('drops history entries containing internal error text before the model sees them', async () => {
    const provider = fakeProvider();
    const service = new AssistantService({
      provider,
      runTools: async () => ({ toolResults: {}, usedTools: [] }),
    });

    await service.chat({
      message: 'Which products are low in stock?',
      history: [
        { role: 'user', content: 'Which products are low in stock?' },
        {
          role: 'assistant',
          content:
            'Invalid `prisma.inventory.findMany()` invocation: The table `public.inventories` does not exist in the current database.',
        },
        { role: 'assistant', content: 'You can add a product from the Products tab.' },
      ],
      context: CONTEXT,
    });

    const sent = provider.calls[0].map((m) => m.content).join('\n');
    assert.ok(!sent.includes('prisma.inventory'));
    assert.ok(!sent.includes('does not exist in the current database'));
    assert.ok(sent.includes('You can add a product from the Products tab.'));
  });
});
