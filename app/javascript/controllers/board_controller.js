import { Controller } from "@hotwired/stimulus"

// Controla o PLAY automático do quadro: executa o algoritmo de Kahn onda a onda.
//
// O algoritmo roda no SERVIDOR (classe Graph, em Ruby). Cada clique em "executar
// onda" conclui o nível liberado; aqui no front só disparamos esse passo em
// intervalos regulares, dando a sensação de animação.
//
// Como cada passo recarrega a página (redirect do Turbo), o estado do "play"
// fica guardado em sessionStorage para sobreviver ao reload e continuar sozinho.
export default class extends Controller {
  static targets = ["stepForm", "playButton", "speed"]
  static values = { available: Number } // quantas tarefas estão liberadas agora

  connect() {
    if (this.playing) {
      this.reflectPlaying()
      this.scheduleStep()
    }
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  togglePlay() {
    this.playing ? this.pause() : this.play()
  }

  play() {
    sessionStorage.setItem("board-playing", "1")
    this.reflectPlaying()
    this.scheduleStep()
  }

  pause() {
    sessionStorage.removeItem("board-playing")
    clearTimeout(this.timer)
    this.reflectPlaying()
  }

  // Agenda o próximo passo — a menos que não haja mais nada liberado (fim).
  scheduleStep() {
    if (this.availableValue <= 0) {
      this.pause()
      return
    }
    this.timer = setTimeout(() => this.stepFormTarget.requestSubmit(), this.intervalMs())
  }

  get playing() {
    return sessionStorage.getItem("board-playing") === "1"
  }

  intervalMs() {
    return this.hasSpeedTarget ? Number(this.speedTarget.value) : 700
  }

  reflectPlaying() {
    if (this.hasPlayButtonTarget) {
      this.playButtonTarget.textContent = this.playing ? "⏸ Pausar" : "▶ Play"
    }
  }
}
