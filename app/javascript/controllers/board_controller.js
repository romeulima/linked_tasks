import { Controller } from "@hotwired/stimulus"

// Play automático: re-dispara "advance_wave" em intervalos. O Kahn roda no
// servidor; cada passo recarrega a página, então o estado do play sobrevive ao
// reload via sessionStorage.
export default class extends Controller {
  static targets = ["stepForm", "playButton", "speed"]
  static values = { available: Number }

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

  // Agenda o próximo passo, a menos que não haja mais nada liberado.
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
