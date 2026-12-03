import { describe, expect, it } from 'vitest'
import { helperCommandLine, isNewer, tagVersion } from './update'

describe('tagVersion', () => {
  it('pulls the version out of release tags', () => {
    expect(tagVersion('beta-v1.3.2')).toBe('1.3.2')
    expect(tagVersion('v2.0')).toBe('2.0')
    expect(tagVersion('nightly')).toBe('')
  })
})

describe('helperCommandLine', () => {
  it('quotes every path so folders with spaces work', () => {
    const line = helperCommandLine('C:\\Temp\\a b\\x.ps1', 'C:\\Program Files\\LazyFish', 'C:\\Temp\\new', 'C:\\Temp\\u.log')
    expect(line).toContain('-File "C:\\Temp\\a b\\x.ps1"')
    expect(line).toContain('-Root "C:\\Program Files\\LazyFish"')
    expect(line.startsWith('/d /s /c "start "" /b powershell.exe')).toBe(true)
  })
  it('refuses paths it cannot quote safely', () => {
    expect(() => helperCommandLine('x.ps1', 'C:\\100%\\LazyFish', 'n', 'l')).toThrow()
    expect(() => helperCommandLine('x.ps1', 'C:\\a"b', 'n', 'l')).toThrow()
  })
})

describe('isNewer', () => {
  it('compares dotted versions numerically', () => {
    expect(isNewer('1.3.3', '1.3.2')).toBe(true)
    expect(isNewer('1.10.0', '1.9.9')).toBe(true)
    expect(isNewer('2.0', '1.9.9')).toBe(true)
    expect(isNewer('1.3.2', '1.3.2')).toBe(false)
    expect(isNewer('1.3.1', '1.3.2')).toBe(false)
    expect(isNewer('1.3', '1.3.0')).toBe(false)
  })
  it('ignores anything that is not a plain version (error pages, garbage)', () => {
    expect(isNewer('<!DOCTYPE html>', '1.3.2')).toBe(false)
    expect(isNewer('', '1.3.2')).toBe(false)
    expect(isNewer('9.9.9-evil', '1.3.2')).toBe(false)
    expect(isNewer('1.3.3', 'dev')).toBe(false)
  })
  it('tolerates surrounding whitespace', () => {
    expect(isNewer(' 1.4.0\r\n', '1.3.2')).toBe(true)
  })
})
