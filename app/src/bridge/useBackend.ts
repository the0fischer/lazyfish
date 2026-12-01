import { useEffect } from 'react'
import { useBackendStore } from './store'

/** Mount once near the root; it subscribes to backend events and loads the first state. */
export function useBackendInit() {
  const init = useBackendStore((s) => s.init)
  useEffect(() => init(), [init])
}

/** Read-only view + actions for any component. */
export function useBackend() {
  return useBackendStore()
}
