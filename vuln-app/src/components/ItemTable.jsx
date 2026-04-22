const BADGE = {
  양호: 'badge badge-good',
  취약: 'badge badge-vuln',
  예외: 'badge badge-except',
}

export default function ItemTable({ items, totalItems, onEdit, onDelete }) {
  if (items.length === 0) {
    const msg = totalItems === 0
      ? '등록된 항목이 없습니다. 위 폼에서 첫 항목을 추가해 보세요.'
      : '검색·필터 조건에 맞는 항목이 없습니다.'
    return (
      <div className="card">
        <div className="empty">{msg}</div>
      </div>
    )
  }

  return (
    <div className="card" style={{ padding: 0 }}>
      <div className="table-wrapper">
        <table>
          <thead>
            <tr>
              <th className="col-no">No.</th>
              <th className="col-item">점검 항목</th>
              <th className="col-system">대상 시스템</th>
              <th className="col-status">상태</th>
              <th className="col-memo">메모</th>
              <th className="col-date">등록일</th>
              <th className="col-actions">관리</th>
            </tr>
          </thead>
          <tbody>
            {items.map((item, i) => (
              <tr key={item.id}>
                <td className="col-no">{i + 1}</td>
                <td className="col-item">{item.checkItem}</td>
                <td className="col-system">{item.targetSystem}</td>
                <td className="col-status">
                  <span className={BADGE[item.status] ?? 'badge'}>{item.status}</span>
                </td>
                <td className="col-memo">{item.memo || '—'}</td>
                <td className="col-date">{item.createdAt}</td>
                <td className="col-actions">
                  <button className="btn-edit" onClick={() => onEdit(item)}>수정</button>
                  <button className="btn-delete" onClick={() => onDelete(item.id)}>삭제</button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
