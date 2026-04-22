export const VALID_STATUSES = ['양호', '취약', '예외']

const MAX = { checkItem: 200, targetSystem: 100, memo: 500 }

export function normalizeItem(raw) {
  if (!raw || typeof raw !== 'object') return null
  const item = {
    id: typeof raw.id === 'string' && raw.id ? raw.id : crypto.randomUUID(),
    checkItem: typeof raw.checkItem === 'string' ? raw.checkItem.slice(0, MAX.checkItem) : '',
    targetSystem: typeof raw.targetSystem === 'string' ? raw.targetSystem.slice(0, MAX.targetSystem) : '',
    status: VALID_STATUSES.includes(raw.status) ? raw.status : '양호',
    memo: typeof raw.memo === 'string' ? raw.memo.slice(0, MAX.memo) : '',
    createdAt: typeof raw.createdAt === 'string' ? raw.createdAt : new Date().toLocaleDateString('ko-KR'),
  }
  // checkItem과 targetSystem이 없으면 손상된 레코드로 간주해 드롭
  if (!item.checkItem || !item.targetSystem) return null
  return item
}

export function normalizeItems(raw) {
  if (!Array.isArray(raw)) return []
  return raw.map(normalizeItem).filter(Boolean)
}

export function validateForm(form) {
  const errors = {}
  const checkItem = (form.checkItem ?? '').trim()
  const targetSystem = (form.targetSystem ?? '').trim()
  const memo = (form.memo ?? '').trim()

  if (!checkItem) errors.checkItem = '점검 항목을 입력하세요.'
  else if (checkItem.length > MAX.checkItem) errors.checkItem = `${MAX.checkItem}자 이내로 입력하세요.`

  if (!targetSystem) errors.targetSystem = '대상 시스템을 입력하세요.'
  else if (targetSystem.length > MAX.targetSystem) errors.targetSystem = `${MAX.targetSystem}자 이내로 입력하세요.`

  if (!VALID_STATUSES.includes(form.status)) errors.status = '유효하지 않은 상태 값입니다.'

  if (memo.length > MAX.memo) errors.memo = `${MAX.memo}자 이내로 입력하세요.`

  return errors
}
