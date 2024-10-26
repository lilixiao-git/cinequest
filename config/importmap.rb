# Pin npm packages by running ./bin/importmap

pin "application", preload: true
pin "@hotwired/turbo-rails", to: "turbo.min.js", preload: true
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"

# Pin your channels
pin "watch_party_channel", to: "channels/watch_party_channel.js"
pin_all_from "app/javascript/channels", under: "channels" # This will pin all files in the channels directory

pin "flatpickr", to: "https://cdn.skypack.dev/flatpickr"
pin "@rails/actioncable", to: "actioncable.esm.js"
pin_all_from "app/javascript/channels", under: "channels"
pin_all_from "app/javascript/controllers", under: "controllers"
