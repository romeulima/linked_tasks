import { Controller } from "@hotwired/stimulus"

// Controla a animação PASSO A PASSO da propagação.
//
// O algoritmo BFS já rodou no servidor (classe Graph, em Ruby): cada nó do SVG
// chega com data-distance = a onda em que a pessoa fica sabendo (0 = origem).
// Aqui no front só revelamos as ondas uma a uma conforme o usuário avança.
export default class extends Controller {
  static targets = ["node", "stepLabel", "infectedCount", "nextButton", "playButton", "speed", "message"]
  static values = { maxDistance: Number }

  connect() {
    this.step = 0
    this.timer = null
    this.render()
  }

  disconnect() {
    this.pause()
  }

  next() {
    if (this.step < this.maxDistanceValue) {
      this.step += 1
      this.render()
    }
    if (this.step >= this.maxDistanceValue) this.pause() // chegou ao fim: para o play
  }

  reset() {
    this.pause()
    this.step = 0
    this.render()
  }

  // Liga/desliga a animação automática.
  togglePlay() {
    if (this.timer) {
      this.pause()
    } else {
      if (this.step >= this.maxDistanceValue) this.step = 0 // recomeça se terminou
      this.timer = setInterval(() => this.next(), this.intervalMs())
      if (this.hasPlayButtonTarget) this.playButtonTarget.textContent = "⏸ Pausar"
      this.render()
    }
  }

  pause() {
    if (this.timer) clearInterval(this.timer)
    this.timer = null
    if (this.hasPlayButtonTarget) this.playButtonTarget.textContent = "▶ Play"
  }

  // Se o usuário mudar a velocidade durante o play, reinicia o cronômetro.
  changeSpeed() {
    if (this.timer) {
      clearInterval(this.timer)
      this.timer = setInterval(() => this.next(), this.intervalMs())
    }
  }

  intervalMs() {
    return this.hasSpeedTarget ? Number(this.speedTarget.value) : 700
  }

  // Pinta cada nó de acordo com a relação entre sua distância e o passo atual.
  render() {
    let infected = 0

    this.nodeTargets.forEach((node) => {
      const raw = node.dataset.distance
      const circle = node.querySelector("circle")
      const badge = node.querySelector(".badge")
      const distance = raw === "" ? null : Number(raw)

      let fill = "#cbd5e1" // padrão: ainda não sabe
      let radius = 18
      badge.textContent = ""

      if (distance !== null && distance <= this.step) {
        infected += 1
        badge.textContent = distance // mostra em qual onda a pessoa soube

        if (distance === 0) {
          fill = "#ef4444" // paciente zero
        } else if (distance === this.step) {
          fill = "#f59e0b" // acabou de saber (onda atual)
          radius = 23
        } else {
          fill = "#3b82f6" // já sabia
        }
      }

      circle.setAttribute("fill", fill)
      circle.setAttribute("r", radius)
    })

    if (this.hasStepLabelTarget) this.stepLabelTarget.textContent = this.step
    if (this.hasInfectedCountTarget) this.infectedCountTarget.textContent = infected

    this.updateControls(infected)
  }

  updateControls(infected) {
    const finished = this.step >= this.maxDistanceValue

    if (this.hasNextButtonTarget) {
      this.nextButtonTarget.disabled = finished
      this.nextButtonTarget.classList.toggle("opacity-40", finished)
      this.nextButtonTarget.classList.toggle("cursor-not-allowed", finished)
    }

    if (this.hasMessageTarget) {
      if (finished) {
        const total = this.nodeTargets.length
        const never = total - infected
        this.messageTarget.textContent =
          never > 0
            ? `Fim da propagação em ${this.maxDistanceValue} ondas. ${never} pessoa(s) nunca ficaram sabendo (estão em outro grupo, sem conexão).`
            : `Fim: em ${this.maxDistanceValue} ondas a rede inteira ficou sabendo.`
      } else {
        this.messageTarget.textContent = ""
      }
    }
  }
}
