// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"


  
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