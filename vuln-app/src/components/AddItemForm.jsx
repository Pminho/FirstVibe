import { useState } from 'react'
import { validateForm } from '../utils/schema'

const EMPTY = { checkItem: '', targetSystem: '', status: '양호', memo: '' }

export default function AddItemForm({ onAdd }) {
  const [form, setForm] = useState(EMPTY)
  const [errors, setErrors] = useState({})

  function set(field, val) {
    setForm(f => ({ ...f, [field]: val }))
    if (errors[field]) setErrors(e => ({ ...e, [field]: undefined }))
  }

  function handleSubmit(e) {
    e.preventDefault()
    const errs = validateForm(form)
    if (Object.keys(errs).length > 0) {
      setErrors(errs)
      return
    }
    onAdd({
      id: crypto.randomUUID(),
      checkItem: form.checkItem.trim(),
      targetSystem: form.targetSystem.trim(),
      status: form.status,
      memo: form.memo.trim(),
      createdAt: new Date().toLocaleDateString('ko-KR'),
    })
    setForm(EMPTY)
    setErrors({})
  }

  return (
    <div className="card">
      <div className="card-title">항목 추가</div>
      <form onSubmit={handleSubmit}>
        <div className="form-grid">
          <div className="form-group">
            <label>점검 항목 *</label>
            <input
              type="text"
              placeholder="ex) SSH 패스워드 정책"
              value={form.checkItem}
              onChange={e => set('checkItem', e.target.value)}
              className={errors.checkItem ? 'error' : ''}
            />
            {errors.checkItem && <span className="form-error">{errors.checkItem}</span>}
          </div>
          <div className="form-group">
            <label>대상 시스템 *</label>
            <input
              type="text"
              placeholder="ex) web-server-01"
              value={form.targetSystem}
              onChange={e => set('targetSystem', e.target.value)}
              className={errors.targetSystem ? 'error' : ''}
            />
            {errors.targetSystem && <span className="form-error">{errors.targetSystem}</span>}
          </div>
          <div className="form-group">
            <label>결과 상태</label>
            <select value={form.status} onChange={e => set('status', e.target.value)}>
              <option>양호</option>
              <option>취약</option>
              <option>예외</option>
            </select>
          </div>
          <div className="form-group">
            <label>메모</label>
            <textarea
              placeholder="비고 사항 입력"
              value={form.memo}
              onChange={e => set('memo', e.target.value)}
              className={errors.memo ? 'error' : ''}
            />
            {errors.memo && <span className="form-error">{errors.memo}</span>}
          </div>
          <button type="submit" className="btn-primary form-submit-btn">
            추가
          </button>
        </div>
      </form>
    </div>
  )
}
