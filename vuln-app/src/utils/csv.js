const HEADERS = ['번호', '점검 항목', '대상 시스템', '상태', '메모', '등록일']

function escape(val) {
  // \r\n → \n, 단독 \r → \n 으로 정규화한 뒤 이스케이프
  const s = String(val ?? '').replace(/\r\n/g, '\n').replace(/\r/g, '\n')
  return s.includes(',') || s.includes('"') || s.includes('\n')
    ? `"${s.replace(/"/g, '""')}"`
    : s
}

export function exportCSV(items) {
  const rows = [
    HEADERS.join(','),
    ...items.map((item, i) =>
      [
        i + 1,
        item.checkItem,
        item.targetSystem,
        item.status,
        item.memo,
        item.createdAt,
      ]
        .map(escape)
        .join(',')
    ),
  ]

  const bom = '﻿'
  const blob = new Blob([bom + rows.join('\r\n')], {
    type: 'text/csv;charset=utf-8;',
  })

  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = `취약점점검결과_${new Date().toISOString().slice(0, 10)}.csv`
  a.click()
  URL.revokeObjectURL(url)
}
