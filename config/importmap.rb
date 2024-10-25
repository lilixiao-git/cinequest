# Pin npm packages by running ./bin/importmap

pin "application", preload: true
pin "@hotwired/turbo-rails", to: "turbo.min.js", preload: true
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "watch_party_channel", to: "channels/watch_party_channel.js"
pin "channels", to: "channels/index.js" # Make sure this is correct
pin_all_from "app/javascript/channels", under: "channels"
pin "flatpickr", to: "https://cdn.skypack.dev/flatpickr"
pin "@rails/actioncable", to: "@rails--actioncable.js" # @7.2.102
pin "channels", to: "channels/channels.js" # Adjust the path if necessary
