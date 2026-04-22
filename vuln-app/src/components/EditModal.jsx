import { useState, useEffect } from 'react'
import { validateForm } from '../utils/schema'

export default function EditModal({ item, onSave, onClose }) {
  const [form, setForm] = useState(item)
  const [errors, setErrors] = useState({})

  useEffect(() => {
    setForm(item)
    setErrors({})
  }, [item])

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
    onSave({
      ...form,
      checkItem: form.checkItem.trim(),
      targetSystem: form.targetSystem.trim(),
      memo: form.memo.trim(),
    })
  }

  return (
    <div className="modal-overlay" onClick={e => e.target === e.currentTarget && onClose()}>
      <div className="modal">
        <div className="modal-header">
          <h2>항목 수정</h2>
          <button className="modal-close" onClick={onClose}>✕</button>
        </div>
        <form onSubmit={handleSubmit}>
          <div className="modal-form">
            <div className="modal-row">
              <div className="form-group">
                <label>점검 항목 *</label>
                <input
                  type="text"
                  value={form.checkItem}
                  onChange={e => set('checkItem', e.target.value)}
                  className={errors.checkItem ? 'error' : ''}
                  autoFocus
                />
                {errors.checkItem && <span className="form-error">{errors.checkItem}</span>}
              </div>
              <div className="form-group">
                <label>대상 시스템 *</label>
                <input
                  type="text"
                  value={form.targetSystem}
                  onChange={e => set('targetSystem', e.target.value)}
                  className={errors.targetSystem ? 'error' : ''}
                />
                {errors.targetSystem && <span className="form-error">{errors.targetSystem}</span>}
              </div>
            </div>
            <div className="form-group">
              <label>결과 상태</label>
              <select value={form.status} onChange={e => set('status', e.target.value)}>
                <option>양호</option>
                <option>취약</option>
                <option>예외</option>
              </select>
              {errors.status && <span className="form-error">{errors.status}</span>}
            </div>
            <div className="form-group">
              <label>메모</label>
              <textarea
                value={form.memo}
                onChange={e => set('memo', e.target.value)}
                placeholder="비고 사항 입력"
                className={errors.memo ? 'error' : ''}
              />
              {errors.memo && <span className="form-error">{errors.memo}</span>}
            </div>
          </div>
          <div className="modal-footer">
            <button type="button" className="btn-cancel" onClick={onClose}>취소</button>
            <button type="submit" className="btn-primary">저장</button>
          </div>
        </form>
      </div>
    </div>
  )
}
