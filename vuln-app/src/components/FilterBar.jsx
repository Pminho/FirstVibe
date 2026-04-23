const STATUSES = ['전체', '양호', '취약', '예외']
const ACTIVE_CLASS = { '전체': 'active', '양호': 'active-good', '취약': 'active-vuln', '예외': 'active-except' }

export default function FilterBar({ search, setSearch, statusFilter, setStatusFilter, total, filtered }) {
  return (
    <div className="card">
      <div style={{ display: 'flex', gap: '10px', alignItems: 'center', flexWrap: 'wrap' }}>
        <input
          type="text"
          placeholder="점검 항목 / 시스템명 검색..."
          value={search}
          onChange={e => setSearch(e.target.value)}
          style={{ flex: 1, minWidth: '200px' }}
        />
        <div className="filter-group">
          {STATUSES.map(s => (
            <button
              key={s}
              className={`filter-btn ${statusFilter === s ? ACTIVE_CLASS[s] : ''}`}
              onClick={() => setStatusFilter(s)}
            >
              {s}
            </button>
          ))}
        </div>
        <span className="result-count">{filtered} / {total}건</span>
      </div>
    </div>
  )
}
