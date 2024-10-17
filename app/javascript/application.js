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
  