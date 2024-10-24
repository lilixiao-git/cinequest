// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import flatpickr from "flatpickr";
import "./channels"
import { createConsumer } from "@rails/actioncable";

const consumer = createConsumer();

export default consumer;

document.addEventListener("turbo:load", function () {
  flatpickr("#watch_party_date", {
      enableTime: true,
      dateFormat: "Y-m-d H:i",
  });
});


  document.addEventListener('turbo:load', function () {
    console.log("JavaScript loaded with Turbo");
    console.log('JavaScript loaded');

    const openModalBtn = document.getElementById('open-review-modal');
    const closeModalBtn = document.getElementById('close-review-modal');
    const modal = document.getElementById('review-modal');

    if (openModalBtn && closeModalBtn && modal) {
      openModalBtn.addEventListener('click', function () {
        modal.classList.remove('hidden');
      });

      closeModalBtn.addEventListener('click', function (event) {
        event.preventDefault();
        modal.classList.add('hidden');
      });
    }
  });

    document.addEventListener('turbolinks:load', function () {
      const openModalBtn = document.getElementById('open-review-modal');
      const closeModalBtn = document.getElementById('close-review-modal');
      const modal = document.getElementById('review-modal');

      if (openModalBtn && closeModalBtn && modal) {
        openModalBtn.addEventListener('click', function () {
          modal.classList.remove('hidden');
        });

        closeModalBtn.addEventListener('click', function (event) {
          event.preventDefault();
          modal.classList.add('hidden');
        });
      }
    });

    document.addEventListener('turbo:load', function () {
      const stars = document.querySelectorAll('#star-rating .star');
      const ratingInput = document.getElementById('selected-rating');
      console.log('JavaScript loaded');
      function updateStarColors(rating) {
        stars.forEach((star, index) => {
          if (index < rating) {
            star.classList.remove('text-gray-400');
            star.classList.add('text-yellow-400');
          } else {
            star.classList.remove('text-yellow-400');
            star.classList.add('text-gray-400');
          }
        });
      }

      stars.forEach(star => {
        star.addEventListener('click', function () {
          const ratingValue = this.getAttribute('data-value');
          ratingInput.value = ratingValue;
          updateStarColors(ratingValue);
        });
      });

      stars.forEach(star => {
        star.addEventListener('mouseover', function () {
          const hoverValue = this.getAttribute('data-value');
          updateStarColors(hoverValue);
        });

        star.addEventListener('mouseout', function () {
          updateStarColors(ratingInput.value);
        });
      });
    });

    document.addEventListener("turbo:load", function() {
      const randomContainer = document.getElementById('random-movies-container');
        const popularContainer = document.getElementById('popular-movies-container');
        const upcomingContainer = document.getElementById('upcoming-movies-container');
        const scrollAmount = 1200;

        function smoothScrollTo(container, target) {
            const start = container.scrollLeft;
            const change = target - start;
            const duration = 500;
            let startTime = null;

            function animateScroll(timestamp) {
                if (!startTime) startTime = timestamp;
                const elapsed = timestamp - startTime;
                const progress = Math.min(elapsed / duration, 1);
                const easeInOut = progress < 0.5 ? 2 * progress * progress : -1 + (4 - 2 * progress) * progress;

                container.scrollLeft = start + change * easeInOut;

                if (elapsed < duration) {
                    requestAnimationFrame(animateScroll);
                }
            }

            requestAnimationFrame(animateScroll);
        }

        function scrollLeft(container) {
            if (container) {
                const target = Math.max(0, container.scrollLeft - scrollAmount);
                smoothScrollTo(container, target);
            } else {
                console.error('Container not found');
            }
        }

        function scrollRight(container) {
            if (container) {
                const maxScrollLeft = container.scrollWidth - container.clientWidth;
                const target = Math.min(maxScrollLeft, container.scrollLeft + scrollAmount);
                smoothScrollTo(container, target);
            } else {
                console.error('Container not found');
            }
        }

        const leftArrows = document.querySelectorAll('.left-arrow');
        const rightArrows = document.querySelectorAll('.right-arrow');

        leftArrows.forEach(arrow => {
            arrow.addEventListener('click', () => {
                const container = arrow.closest('.relative').querySelector('.flex');
                scrollLeft(container);
            });
        });

        rightArrows.forEach(arrow => {
            arrow.addEventListener('click', () => {
                const container = arrow.closest('.relative').querySelector('.flex');
                scrollRight(container);
            });
        });
    });

    document.addEventListener("scroll", () => {
      const searchBar = document.querySelector(".fixed-search-bar");
      const buttonText = document.getElementById('search-text');
      const searchButton = document.getElementById('search-button');

      if (window.scrollY > 30) {
        searchBar.classList.add("scrolled");
        buttonText.innerHTML = `<img src="${document.getElementById('search-button').dataset.magnifier}" alt="Search" class="h-5 w-5 invert" />`;
        searchButton.classList.add("circular");
      } else {
        searchBar.classList.remove("scrolled");
        buttonText.innerHTML = 'Search';
        searchButton.classList.remove("circular");
      }
    });

    class Spotlight {
      constructor(containerElement) {
          this.container = containerElement;
          this.cards = Array.from(this.container.children);
          this.mouse = { x: 0, y: 0 };
          this.containerSize = { w: 0, h: 0 };
          this.spotlight = this.createSpotlight();
          this.initContainer = this.initContainer.bind(this);
          this.onMouseMove = this.onMouseMove.bind(this);
          this.init();
      }
  
      createSpotlight() {
          const spotlight = document.createElement('div');
          spotlight.className = 'spotlight';
          this.container.appendChild(spotlight);
          return spotlight;
      }
  
      initContainer() {
          this.containerSize.w = this.container.offsetWidth;
          this.containerSize.h = this.container.offsetHeight;
      }
  
      onMouseMove(event) {
        const { clientX, clientY } = event;
        const rect = this.container.getBoundingClientRect();  // Get container dimensions and position
        const x = clientX - rect.left;
        const y = clientY - rect.top;
    
        // Make sure the spotlight stays inside the container boundaries
        const isInside = x >= 0 && x <= rect.width && y >= 0 && y <= rect.height;
    
        if (isInside) {
            const spotlightSize = 150;  // Same size as defined in the CSS
    
            // Calculate the spotlight position relative to the container
            this.spotlight.style.left = `${x - spotlightSize / 2}px`;  // Center horizontally
            this.spotlight.style.top = `${y - spotlightSize / 2}px`;   // Center vertically
    
            // Apply the effect to the cards
            this.cards.forEach((card) => {
                const cardRect = card.getBoundingClientRect();
                const cardX = cardRect.left - rect.left + (cardRect.width / 2);
                const cardY = cardRect.top - rect.top + (cardRect.height / 2);
                const offsetX = x - cardX;
                const offsetY = y - cardY;
    
                // Set CSS variables for card animations/effects
                card.style.setProperty('--mouse-x', `${offsetX}px`);
                card.style.setProperty('--mouse-y', `${offsetY}px`);
            });
        }
    }
    
  
      init() {
          this.initContainer();
          window.addEventListener('resize', this.initContainer);
          window.addEventListener('mousemove', this.onMouseMove);
      }
  }
  
  // Init Spotlight
  const spotlights = document.querySelectorAll('[data-spotlight]');
  spotlights.forEach((spotlight) => {
      new Spotlight(spotlight);
  });