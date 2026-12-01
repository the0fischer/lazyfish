// @vitest-environment node
import { describe, expect, it } from 'vitest'
import { validBackendRequest, validProfileName } from './ipcSecurity'

describe('Electron to AHK request validation', () => {
  it('allows known, correctly shaped setting and profile requests', () => {
    expect(validBackendRequest('set', { key: 'HoldRodCastDuration', value: 1000 })).toBe(true)
    expect(validBackendRequest('setMany', { values: { AutoBlurCamera: false, RestartDelay: 1000 } })).toBe(true)
    expect(validBackendRequest('profile.select', { name: 'My Profile 1' })).toBe(true)
  })

  it('rejects unknown message types, extra fields, oversized payloads and nested values', () => {
    expect(validBackendRequest('arbitrary', {})).toBe(false)
    expect(validBackendRequest('start', { command: 'anything' })).toBe(false)
    expect(validBackendRequest('set', { key: 'x', value: { nested: true } })).toBe(false)
    expect(validBackendRequest('code.import', { code: 'x'.repeat(12_001) })).toBe(false)
  })

  it('rejects profile names that can escape or alter a Windows path', () => {
    for (const name of ['..', '../outside', 'a\\b', 'folder/name', 'bad.', 'bad ', 'a\u0001b']) {
      expect(validProfileName(name)).toBe(false)
      expect(validBackendRequest('profile.select', { name })).toBe(false)
    }
  })
})
