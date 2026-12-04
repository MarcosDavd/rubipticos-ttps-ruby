import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    labels: Array,
    counts: Array
  }

  connect() {
    if (!window.Chart) {
      throw new Error("Chart.js no está disponible para el gráfico de registros.")
    }

    this.chart = new window.Chart(this.element, {
      type: "line",
      data: {
        labels: this.labelsValue,
        datasets: [{
          label: "Usuarios registrados",
          data: this.countsValue,
          borderColor: "#9b2638",
          borderWidth: 2,
          pointRadius: 0,
          pointHoverRadius: 4,
          tension: 0.35
        }]
      },
      options: {
        responsive: true,
        interaction: {
          intersect: false,
          mode: "index"
        },
        plugins: {
          legend: {
            display: false
          }
        },
        scales: {
          x: {
            title: {
              display: true,
              text: "Mes"
            },
            grid: {
              color: "rgba(35, 48, 68, 0.08)"
            },
            ticks: {
              maxRotation: 0,
              autoSkip: true,
              maxTicksLimit: 12
            }
          },
          y: {
            beginAtZero: true,
            title: {
              display: true,
              text: "Usuarios registrados"
            },
            grid: {
              color: "rgba(35, 48, 68, 0.08)"
            },
            ticks: {
              precision: 0
            }
          }
        }
      }
    })
  }

  disconnect() {
    this.chart?.destroy()
  }
}
