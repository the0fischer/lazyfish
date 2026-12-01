import { describe, expect, it } from 'vitest'
import { cn } from './cn'

describe('cn', () => {
  it('joins and drops falsy values', () => {
    expect(cn('a', false, null, 'b')).toBe('a b')
  })

  it('lets the last Tailwind class win', () => {
    expect(cn('px-2', 'px-4')).toBe('px-4')
  })
})
