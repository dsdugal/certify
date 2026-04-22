import { Controller } from "@hotwired/stimulus"
import { Chart, registerables } from "chart.js"

Chart.register(...registerables)

const DEFAULT_COLORS = ["#3366CC", "#DC3912", "#FF9900", "#109618", "#990099", "#3B3EAC", "#0099C6"]

export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    type: { type: String, default: "bar" },
    segments: Object,
    colors: Array
  }

  connect() {
    if (!this.hasSegmentsValue || !this.hasCanvasTarget) return

    const labels = Object.keys(this.segmentsValue)
    const values = Object.values(this.segmentsValue).map((v) => Number(v))
    const palette = this.hasColorsValue && this.colorsValue.length > 0
      ? this.colorsValue
      : DEFAULT_COLORS
    const segmentColors = labels.map((_, i) => palette[i % palette.length])

    const isCircular = this.typeValue === "pie" || this.typeValue === "doughnut"
    const ctx = this.canvasTarget.getContext("2d")

    const config = {
      type: this.typeValue,
      data: {
        labels,
        datasets: [
          {
            label: "Count",
            data: values,
            backgroundColor: segmentColors,
            borderColor: segmentColors,
            borderWidth: 1
          }
        ]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: {
            display: isCircular,
            position: "bottom"
          }
        },
        scales: isCircular
          ? {}
          : {
              y: { beginAtZero: true, ticks: { precision: 0 } }
            }
      }
    }

    if (this.typeValue === "doughnut") {
      config.options.cutout = "50%"
    }

    this.chart = new Chart(ctx, config)
  }

  disconnect() {
    this.chart?.destroy()
    this.chart = null
  }
}
