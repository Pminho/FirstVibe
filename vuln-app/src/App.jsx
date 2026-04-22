import { useState, useMemo } from 'react'
import { useLocalStorage } from './hooks/useLocalStorage'
import { normalizeItems } from './utils/schema'
import Header from './components/Header'
import AddItemForm from './components/AddItemForm'
import FilterBar from './components/FilterBar'
import ItemTable from './components/ItemTable'
import EditModal from './components/EditModal'

export default function App() {
  const [items, setItems] = useLocalStorage('vuln-items', [], normalizeItems)
  const [search, setSearch] = useState('')
  const [statusFilter, setStatusFilter] = useState('전체')
  const [editingId, setEditingId] = useState(null)

  // 항상 items 배열에서 최신 데이터를 참조 → stale snapshot 방지
  const editingItem = editingId ? (items.find(i => i.id === editingId) ?? null) : null

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    return items.filter(item => {
      const matchSearch =
        !q ||
        item.checkItem.toLowerCase().includes(q) ||
        item.targetSystem.toLowerCase().includes(q) ||
        item.memo.toLowerCase().includes(q)
      const matchStatus = statusFilter === '전체' || item.status === statusFilter
      return matchSearch && matchStatus
    })
  }, [items, search, statusFilter])

  const summary = useMemo(() => ({
    total: items.length,
    good: items.filter(i => i.status === '양호').length,
    vuln: items.filter(i => i.status === '취약').length,
    except: items.filter(i => i.status === '예외').length,
  }), [items])

  function handleAdd(item) {
    setItems(prev => [item, ...prev])
  }

  function handleDelete(id) {
    if (!confirm('이 항목을 삭제하시겠습니까?')) return
    setItems(prev => prev.filter(i => i.id !== id))
  }

  function handleSave(updated) {
    setItems(prev => prev.map(i => (i.id === updated.id ? updated : i)))
    setEditingId(null)
  }

  return (
    <>
      <Header allItems={items} filteredItems={filtered} />
      <main className="main">
        <div className="summary">
          <span className="chip chip-total">전체 {summary.total}건</span>
          <span className="chip chip-good">양호 {summary.good}건</span>
          <span className="chip chip-vuln">취약 {summary.vuln}건</span>
          <span className="chip chip-except">예외 {summary.except}건</span>
        </div>

        <AddItemForm onAdd={handleAdd} />

        <FilterBar
          search={search}
          setSearch={setSearch}
          statusFilter={statusFilter}
          setStatusFilter={setStatusFilter}
          total={items.length}
          filtered={filtered.length}
        />

        <ItemTable
          items={filtered}
          totalItems={items.length}
          onEdit={item => setEditingId(item.id)}
          onDelete={handleDelete}
        />
      </main>

      {editingItem && (
        <EditModal
          item={editingItem}
          onSave={handleSave}
          onClose={() => setEditingId(null)}
        />
      )}
    </>
  )
}
