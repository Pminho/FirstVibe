import { useState, useEffect } from 'react'

export function useLocalStorage(key, initialValue, transform) {
  const [value, setValue] = useState(() => {
    try {
      const stored = localStorage.getItem(key)
      if (!stored) return initialValue
      const parsed = JSON.parse(stored)
      return transform ? transform(parsed) : parsed
    } catch {
      return initialValue
    }
  })

  useEffect(() => {
    localStorage.setItem(key, JSON.stringify(value))
  }, [key, value])

  return [value, setValue]
}
