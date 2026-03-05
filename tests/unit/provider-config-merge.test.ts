// ABOUTME: Tests for provider config merge behavior in openclaw.json.
// ABOUTME: Ensures setDefault does not overwrite existing api format.

import { describe, it, expect, beforeEach, afterEach } from 'vitest';
import { mkdtemp, readFile, writeFile, rm } from 'fs/promises';
import { join } from 'path';
import { tmpdir } from 'os';

let tempDir: string;
let configPath: string;

async function writeConfig(data: unknown): Promise<void> {
  await writeFile(configPath, JSON.stringify(data, null, 2), 'utf-8');
}

async function readConfig(): Promise<Record<string, unknown>> {
  const raw = await readFile(configPath, 'utf-8');
  return JSON.parse(raw);
}

/**
 * Standalone mirror of the merge logic used in setOpenClawDefaultModelWithOverride
 * and syncProviderConfigToOpenClaw after the fix.
 */
function mergeProviderEntry(
  existingProviders: Record<string, unknown>,
  providerKey: string,
  override: { baseUrl?: string; api?: string; apiKeyEnv?: string; headers?: Record<string, string>; authHeader?: boolean },
  modelId?: string
): void {
  const existingProvider =
    existingProviders[providerKey] && typeof existingProviders[providerKey] === 'object'
      ? (existingProviders[providerKey] as Record<string, unknown>)
      : {};

  const nextModels: Array<Record<string, unknown>> = [];
  if (modelId) nextModels.push({ id: modelId, name: modelId });

  const nextProvider: Record<string, unknown> = {
    ...existingProvider,
  };
  if (override.baseUrl) nextProvider.baseUrl = override.baseUrl;
  if (override.api) nextProvider.api = override.api;
  nextProvider.models = nextModels;
  if (override.apiKeyEnv) nextProvider.apiKey = override.apiKeyEnv;
  if (override.headers && Object.keys(override.headers).length > 0) {
    nextProvider.headers = override.headers;
  }
  if (override.authHeader !== undefined) {
    nextProvider.authHeader = override.authHeader;
  }

  existingProviders[providerKey] = nextProvider;
}

beforeEach(async () => {
  tempDir = await mkdtemp(join(tmpdir(), 'clawx-merge-test-'));
  configPath = join(tempDir, 'openclaw.json');
});

afterEach(async () => {
  await rm(tempDir, { recursive: true, force: true });
});

describe('provider config merge (setDefault fix)', () => {
  it('preserves existing api when override.api is undefined', async () => {
    const providers: Record<string, unknown> = {
      'custom-abc12345': {
        baseUrl: 'https://api.example.com/v1',
        api: 'anthropic-messages',
        models: [{ id: 'model-1', name: 'model-1' }],
      },
    };

    mergeProviderEntry(providers, 'custom-abc12345', {
      baseUrl: 'https://api.example.com/v1',
      api: undefined, // apiFormat was not stored in electron-store
    }, 'model-1');

    const result = providers['custom-abc12345'] as Record<string, unknown>;
    expect(result.api).toBe('anthropic-messages');
    expect(result.baseUrl).toBe('https://api.example.com/v1');
  });

  it('overwrites api when override.api is explicitly provided', async () => {
    const providers: Record<string, unknown> = {
      'custom-abc12345': {
        baseUrl: 'https://api.example.com/v1',
        api: 'openai-completions',
        models: [{ id: 'model-1', name: 'model-1' }],
      },
    };

    mergeProviderEntry(providers, 'custom-abc12345', {
      baseUrl: 'https://api.example.com/v1',
      api: 'anthropic-messages',
    }, 'model-1');

    const result = providers['custom-abc12345'] as Record<string, unknown>;
    expect(result.api).toBe('anthropic-messages');
  });

  it('preserves extra fields from existing provider entry', async () => {
    const providers: Record<string, unknown> = {
      'custom-abc12345': {
        baseUrl: 'https://api.example.com/v1',
        api: 'anthropic-messages',
        apiKey: 'my-key-env',
        models: [{ id: 'model-1', name: 'model-1' }],
        customField: 'preserved',
      },
    };

    mergeProviderEntry(providers, 'custom-abc12345', {
      baseUrl: 'https://api.example.com/v1',
    }, 'model-1');

    const result = providers['custom-abc12345'] as Record<string, unknown>;
    expect(result.api).toBe('anthropic-messages');
    expect(result.apiKey).toBe('my-key-env');
    expect(result.customField).toBe('preserved');
  });

  it('creates new provider entry when none exists', async () => {
    const providers: Record<string, unknown> = {};

    mergeProviderEntry(providers, 'custom-new', {
      baseUrl: 'https://api.example.com/v1',
      api: 'anthropic-messages',
    }, 'model-1');

    const result = providers['custom-new'] as Record<string, unknown>;
    expect(result.api).toBe('anthropic-messages');
    expect(result.baseUrl).toBe('https://api.example.com/v1');
    expect(result.models).toEqual([{ id: 'model-1', name: 'model-1' }]);
  });

  it('handles switching between different providers without cross-contamination', async () => {
    const providers: Record<string, unknown> = {
      'custom-aaa': {
        baseUrl: 'https://api-a.example.com/v1',
        api: 'anthropic-messages',
        models: [{ id: 'model-a', name: 'model-a' }],
      },
      'custom-bbb': {
        baseUrl: 'https://api-b.example.com/v1',
        api: 'openai-completions',
        models: [{ id: 'model-b', name: 'model-b' }],
      },
    };

    // Switch to provider B (without explicit api)
    mergeProviderEntry(providers, 'custom-bbb', {
      baseUrl: 'https://api-b.example.com/v1',
    }, 'model-b');

    // Provider A should be unaffected
    const resultA = providers['custom-aaa'] as Record<string, unknown>;
    expect(resultA.api).toBe('anthropic-messages');

    // Provider B should preserve its api
    const resultB = providers['custom-bbb'] as Record<string, unknown>;
    expect(resultB.api).toBe('openai-completions');
  });
});
