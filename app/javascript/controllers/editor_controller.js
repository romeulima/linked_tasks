import { Controller } from "@hotwired/stimulus"

// Editor do grafo: cria/remove vértices e arestas clicando direto no SVG.
//
// Não mexe no algoritmo — apenas dispara formulários Rails (Turbo) que alteram
// o banco. A cada alteração a página é re-renderizada com o grafo atualizado.
//
// Modos:
//   "off"     — clique não faz nada (modo simulação)
//   "add"     — clicar no vazio cria uma pessoa naquele ponto
//   "connect" — clicar em dois nós cria a conexão entre eles
//   "remove"  — clicar num nó o apaga; clicar numa aresta a apaga
export default class extends Controller {
  static targets = [
    "personForm", "personName", "personX", "personY",
    "connForm", "connA", "connB",
    "deleteForm", "status", "modeButton"
  ]

  connect() {
    this.mode = "off"
    this.firstId = null
  }

  setMode(event) {
    const mode = event.params.mode
    this.mode = this.mode === mode ? "off" : mode // clicar de novo desliga
    this.firstId = null
    this.clearHighlights()
    this.refreshButtons()
    this.showStatus()
  }

  // Clique em qualquer lugar do SVG.
  canvasClick(event) {
    if (this.mode !== "add") return
    if (event.target.closest("[data-person-id]")) return // não cria em cima de um nó

    const svg = this.element.querySelector("svg")
    const point = svg.createSVGPoint()
    point.x = event.clientX
    point.y = event.clientY
    const { x, y } = point.matrixTransform(svg.getScreenCTM().inverse())

    const name = window.prompt("Nome da nova pessoa:")
    if (!name) return

    this.personNameTarget.value = name
    this.personXTarget.value = Math.round(x)
    this.personYTarget.value = Math.round(y)
    this.personFormTarget.requestSubmit()
  }

  // Clique num nó (vértice).
  nodeClick(event) {
    if (this.mode === "off" || this.mode === "add") return
    event.stopPropagation()
    const id = event.currentTarget.dataset.personId

    if (this.mode === "remove") {
      if (window.confirm("Remover esta pessoa e todas as suas conexões?")) {
        this.submitDelete(`/people/${id}`)
      }
      return
    }

    if (this.mode === "connect") {
      if (this.firstId === null) {
        this.firstId = id
        this.highlight(event.currentTarget)
        this.showStatus("Agora clique na segunda pessoa.")
      } else if (this.firstId !== id) {
        this.connATarget.value = this.firstId
        this.connBTarget.value = id
        this.connFormTarget.requestSubmit()
      }
    }
  }

  // Clique numa aresta (linha).
  edgeClick(event) {
    if (this.mode !== "remove") return
    const id = event.currentTarget.dataset.connectionId
    if (id && window.confirm("Remover esta conexão?")) {
      this.submitDelete(`/connections/${id}`)
    }
  }

  submitDelete(action) {
    this.deleteFormTarget.action = action
    this.deleteFormTarget.requestSubmit()
  }

  highlight(node) {
    node.querySelector("circle").setAttribute("stroke", "#0ea5e9")
  }

  clearHighlights() {
    this.element.querySelectorAll("svg circle").forEach((c) =>
      c.setAttribute("stroke", "white")
    )
  }

  refreshButtons() {
    this.modeButtonTargets.forEach((btn) => {
      const active = btn.dataset.editorModeParam === this.mode
      btn.classList.toggle("ring-2", active)
      btn.classList.toggle("ring-sky-500", active)
    })
  }

  showStatus(extra) {
    const labels = {
      off: "Modo simulação. Use os botões acima para editar a rede.",
      add: "Clique num espaço vazio para adicionar uma pessoa.",
      connect: "Clique em duas pessoas para conectá-las.",
      remove: "Clique numa pessoa ou numa conexão para removê-la."
    }
    if (this.hasStatusTarget) this.statusTarget.textContent = extra || labels[this.mode]
  }
}
