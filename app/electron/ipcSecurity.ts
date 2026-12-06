const backendRequests = new Set([
  'hello', 'ping', 'getState', 'set', 'setMany', 'profile.select', 'profile.new', 'profile.duplicate', 'profile.delete',
  'start', 'stop', 'toggle', 'save', 'reload', 'quit', 'keeper.pick', 'webhook.test', 'detect.start', 'detect.stop',
  'picker.start', 'code.import', 'code.export', 'undo', 'stats.get',
])

export function validProfileName(value: unknown): value is string {
  if (typeof value !== 'string' || value.length === 0 || value.length > 64 || value === '.' || value === '..') return false
  if (/[\\/:*?"<>|]/.test(value) || /[. ]$/.test(value)) return false
  return !Array.from(value).some((char) => {
    const code = char.charCodeAt(0)
    return code < 32 || code === 127
  })
}

export function validBackendRequest(type: unknown, payload: unknown): type is string {
  if (typeof type !== 'string' || !backendRequests.has(type)) return false
  const p = payload === undefined ? {} : payload
  if (!p || typeof p !== 'object' || Array.isArray(p) || Object.getPrototypeOf(p) !== Object.prototype) return false
  let size: number
  try {
    size = Buffer.byteLength(JSON.stringify(p), 'utf8')
  } catch {
    return false
  }
  if (size > 16 * 1024) return false
  const fields = p as Record<string, unknown>
  const only = (...keys: string[]) => Object.keys(fields).every((key) => keys.includes(key)) && keys.every((key) => key in fields)
  const scalar = (v: unknown) =>
    typeof v === 'boolean' || (typeof v === 'number' && Number.isFinite(v)) || (typeof v === 'string' && v.length <= 8192)
  const settingKey = (v: unknown) => typeof v === 'string' && /^[A-Za-z][A-Za-z0-9_]{0,127}$/.test(v)

  if (type === 'set' && (!only('key', 'value') || !settingKey(fields.key) || !scalar(fields.value))) return false
  if (type === 'setMany') {
    const values = fields.values
    if (!only('values') || !values || typeof values !== 'object' || Array.isArray(values) || Object.getPrototypeOf(values) !== Object.prototype) return false
    const entries = Object.entries(values as Record<string, unknown>)
    if (entries.length > 200 || entries.some(([key, value]) => !settingKey(key) || !scalar(value))) return false
  }
  if (['profile.select', 'profile.new', 'profile.delete'].includes(type) && (!only('name') || !validProfileName(fields.name))) return false
  if (type === 'profile.duplicate' && (!only('name', 'from') || !validProfileName(fields.name) || !validProfileName(fields.from))) return false
  if (type === 'keeper.pick' && (!only('which') || typeof fields.which !== 'string' || fields.which.length > 32)) return false
  if (type === 'picker.start' && (!only('key') || !settingKey(fields.key))) return false
  if (type === 'code.import' && (!only('code') || typeof fields.code !== 'string' || fields.code.length > 12_000)) return false
  if (!['set', 'setMany', 'profile.select', 'profile.new', 'profile.delete', 'profile.duplicate', 'keeper.pick', 'picker.start', 'code.import'].includes(type) && Object.keys(fields).length !== 0) return false
  return true
}
