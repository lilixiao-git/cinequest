// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import flatpickr from "flatpickr"
import consumer from "./channels/consumer"
import "./channels/index"

// Single turbo:load event listener for all functionality
document.addEventListener("turbo:load", function () {
  console.log("JavaScript loaded with Turbo")
  
  // Initialize flatpickr
  flatpickr("#watch_party_date", {
    enableTime: true,
    dateFormat: "Y-m-d H:i",
  })

  // Modal functionality
  initializeModal()
  
  // Star rating functionality
  initializeStarRating()
  
  // Movie container scrolling
  initializeMovieScrolling()
  
  // Search bar scroll behavior
  initializeSearchBar()
  
  // Spotlight effect
  initializeSpotlight()
  
  // Chat functionality
  initializeChat()
})

// Initialize Modal
function initializeModal() {
  const openModalBtn = document.getElementById('open-review-modal')
  const closeModalBtn = document.getElementById('close-review-modal')
  const modal = document.getElementById('review-modal')

  if (openModalBtn && closeModalBtn && modal) {
    openModalBtn.addEventListener('click', function () {
      modal.classList.remove('hidden')
    })

    closeModalBtn.addEventListener('click', function (event) {
      event.preventDefault()
      modal.classList.add('hidden')
    })
  }
}

// Initialize Star Rating
function initializeStarRating() {
  const stars = document.querySelectorAll('#star-rating .star')
  const ratingInput = document.getElementById('selected-rating')
  
  if (!stars.length || !ratingInput) return

  function updateStarColors(rating) {
    stars.forEach((star, index) => {
      if (index < rating) {
        star.classList.remove('text-gray-400')
        star.classList.add('text-yellow-400')
      } else {
        star.classList.remove('text-yellow-400')
        star.classList.add('text-gray-400')
      }
    })
  }

  stars.forEach(star => {
    star.addEventListener('click', function () {
      const ratingValue = this.getAttribute('data-value')
      ratingInput.value = ratingValue
      updateStarColors(ratingValue)
    })

    star.addEventListener('mouseover', function () {
      const hoverValue = this.getAttribute('data-value')
      updateStarColors(hoverValue)
    })

    star.addEventListener('mouseout', function () {
      updateStarColors(ratingInput.value)
    })
  })
}

// Initialize Movie Scrolling
function initializeMovieScrolling() {
  const scrollAmount = 1200

  function smoothScrollTo(container, target) {
    const start = container.scrollLeft
    const change = target - start
    const duration = 500
    let startTime = null

    function animateScroll(timestamp) {
      if (!startTime) startTime = timestamp
      const elapsed = timestamp - startTime
      const progress = Math.min(elapsed / duration, 1)
      const easeInOut = progress < 0.5 ? 2 * progress * progress : -1 + (4 - 2 * progress) * progress

      container.scrollLeft = start + change * easeInOut

      if (elapsed < duration) {
        requestAnimationFrame(animateScroll)
      }
    }

    requestAnimationFrame(animateScroll)
  }

  function scrollLeft(container) {
    if (container) {
      const target = Math.max(0, container.scrollLeft - scrollAmount)
      smoothScrollTo(container, target)
    }
  }

  function scrollRight(container) {
    if (container) {
      const maxScrollLeft = container.scrollWidth - container.clientWidth
      const target = Math.min(maxScrollLeft, container.scrollLeft + scrollAmount)
      smoothScrollTo(container, target)
    }
  }

  const leftArrows = document.querySelectorAll('.left-arrow')
  const rightArrows = document.querySelectorAll('.right-arrow')

  leftArrows.forEach(arrow => {
    arrow.addEventListener('click', () => {
      const container = arrow.closest('.relative').querySelector('.flex')
      scrollLeft(container)
    })
  })

  rightArrows.forEach(arrow => {
    arrow.addEventListener('click', () => {
      const container = arrow.closest('.relative').querySelector('.flex')
      scrollRight(container)
    })
  })
}

// Initialize Search Bar
function initializeSearchBar() {
  document.addEventListener("scroll", () => {
    const searchBar = document.querySelector(".fixed-search-bar")
    const buttonText = document.getElementById('search-text')
    const searchButton = document.getElementById('search-button')

    if (!searchBar || !buttonText || !searchButton) return

    if (window.scrollY > 30) {
      searchBar.classList.add("scrolled")
      buttonText.innerHTML = `<img src="${searchButton.dataset.magnifier}" alt="Search" class="h-5 w-5 invert" />`
      searchButton.classList.add("circular")
    } else {
      searchBar.classList.remove("scrolled")
      buttonText.innerHTML = 'Search'
      searchButton.classList.remove("circular")
    }
  })
}

// Initialize Spotlight Effect
function initializeSpotlight() {
  const spotlights = document.querySelectorAll('[data-spotlight]')
  spotlights.forEach(spotlight => new Spotlight(spotlight))
}

// Spotlight Class
class Spotlight {
  constructor(containerElement) {
    this.container = containerElement
    this.cards = Array.from(this.container.children)
    this.mouse = { x: 0, y: 0 }
    this.containerSize = { w: 0, h: 0 }
    this.spotlight = this.createSpotlight()
    this.initContainer = this.initContainer.bind(this)
    this.onMouseMove = this.onMouseMove.bind(this)
    this.init()
  }

  createSpotlight() {
    const spotlight = document.createElement('div')
    spotlight.className = 'spotlight'
    this.container.appendChild(spotlight)
    return spotlight
  }

  initContainer() {
    this.containerSize.w = this.container.offsetWidth
    this.containerSize.h = this.container.offsetHeight
  }

  onMouseMove(event) {
    const rect = this.container.getBoundingClientRect()
    const x = event.clientX - rect.left
    const y = event.clientY - rect.top

    const isInside = x >= 0 && x <= rect.width && y >= 0 && y <= rect.height

    if (isInside) {
      const spotlightSize = 150

      this.spotlight.style.left = `${x - spotlightSize / 2}px`
      this.spotlight.style.top = `${y - spotlightSize / 2}px`

      this.cards.forEach((card) => {
        const cardRect = card.getBoundingClientRect()
        const cardX = cardRect.left - rect.left + (cardRect.width / 2)
        const cardY = cardRect.top - rect.top + (cardRect.height / 2)
        const offsetX = x - cardX
        const offsetY = y - cardY

        card.style.setProperty('--mouse-x', `${offsetX}px`)
        card.style.setProperty('--mouse-y', `${offsetY}px`)
      })
    }
  }

  init() {
    this.initContainer()
    window.addEventListener('resize', this.initContainer)
    window.addEventListener('mousemove', this.onMouseMove)
  }
}

// Initialize Chat
function initializeChat() {
  const copyLinkButton = document.getElementById('copy-link-button')
  if (copyLinkButton) {
    copyLinkButton.addEventListener('click', async () => {
      const url = window.location.href
      try {
        await navigator.clipboard.writeText(url)
        alert('Invite link copied to clipboard!')
      } catch (err) {
        console.error('Failed to copy: ', err)
      }
    })
  }
}