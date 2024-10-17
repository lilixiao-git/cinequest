// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

document.addEventListener('DOMContentLoaded', function () {
    const relatedMoviesContainer = document.getElementById('related-movies-container');
  
    relatedMoviesContainer.addEventListener('wheel', function (event) {
      if (event.deltaY !== 0) {
        event.preventDefault(); // Prevent the default vertical scrolling
        this.scrollLeft += event.deltaY; // Scroll horizontally based on vertical wheel movement
      }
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

    document.addEventListener('turbo:load', function () { // Change to turbo:load
      const stars = document.querySelectorAll('#star-rating .star');
      const ratingInput = document.getElementById('selected-rating');
      console.log('JavaScript loaded');
      // Function to update star colors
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

      // Add click event listeners to each star
      stars.forEach(star => {
        star.addEventListener('click', function () {
          const ratingValue = this.getAttribute('data-value');
          ratingInput.value = ratingValue;  // Update hidden input value
          updateStarColors(ratingValue);    // Update the star colors based on the clicked value
        });
      });

      // Optional: Add hover effect if needed
      stars.forEach(star => {
        star.addEventListener('mouseover', function () {
          const hoverValue = this.getAttribute('data-value');
          updateStarColors(hoverValue); // Temporarily update stars on hover
        });

        star.addEventListener('mouseout', function () {
          updateStarColors(ratingInput.value); // Restore stars based on the actual selected rating
        });
      });
    });