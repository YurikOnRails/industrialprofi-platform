import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["container", "overlay", "panel", "title", "description", "status"]

    connect() {
        // Скрываем drawer при старте
        this.close()
    }

    // Открытие drawer с передачей данных через dataset
    open(event) {
        event.preventDefault()

        // Получаем данные из нажатого элемента
        const { title, description, status } = event.currentTarget.dataset

        // Заполняем контент
        this.titleTarget.textContent = title
        this.descriptionTarget.innerHTML = description || "Описание временно недоступно."

        // Можем менять цвет бейджа статуса (по желанию)
        // this.statusTarget.textContent = status 

        // Показываем контейнер
        this.containerTarget.classList.remove("invisible", "pointer-events-none")
        this.containerTarget.classList.add("z-50") // Поднимаем наверх

        // Анимация Overlay (Fade In)
        this.overlayTarget.classList.remove("opacity-0")
        this.overlayTarget.classList.add("opacity-100")

        // Анимация Panel (Slide In)
        this.panelTarget.classList.remove("translate-x-full")
        this.panelTarget.classList.add("translate-x-0")
    }

    close() {
        // Анимация выезда Overlay
        this.overlayTarget.classList.remove("opacity-100")
        this.overlayTarget.classList.add("opacity-0")

        // Анимация выезда Panel
        this.panelTarget.classList.remove("translate-x-0")
        this.panelTarget.classList.add("translate-x-full")

        // Скрываем контейнер после завершения анимации (500ms стандартно для transition)
        setTimeout(() => {
            this.containerTarget.classList.add("invisible", "pointer-events-none")
            this.containerTarget.classList.remove("z-50")
        }, 500)
    }
}
