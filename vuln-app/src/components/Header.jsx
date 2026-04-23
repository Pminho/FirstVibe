import { exportCSV } from '../utils/csv'

export default function Header({ allItems, filteredItems }) {
  const isFiltered = filteredItems.length !== allItems.length

  return (
    <header className="header">
      <h1>취약점 점검 결과 정리 도구</h1>
      <div className="header-actions">
        {isFiltered && (
          <button
            className="btn-csv btn-csv-secondary"
            onClick={() => exportCSV(filteredItems)}
            title="현재 필터 결과만 내보내기"
          >
            필터 결과 ({filteredItems.length}건)
          </button>
        )}
        <button
          className="btn-csv"
          onClick={() => exportCSV(allItems)}
          disabled={allItems.length === 0}
          title="전체 항목을 CSV로 내보내기"
        >
          전체 내보내기 ({allItems.length}건)
        </button>
      </div>
    </header>
  )
}
