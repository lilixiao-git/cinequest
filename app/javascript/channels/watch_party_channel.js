// app/javascript/channels/watch_party_channel.js
import consumer from './consumer';

document.addEventListener("turbo:load", function () {
    const messagesDiv = document.getElementById('chat-box');
    const watchPartyId = messagesDiv.dataset.watchPartyId;

    // Function to scroll to the bottom of the chat box
    function scrollToBottom() {
        messagesDiv.scrollTop = messagesDiv.scrollHeight;
    }

    consumer.subscriptions.create({ channel: 'ApplicationCable::WatchPartyChannel', watch_party_id: watchPartyId }, {
        connected() {
            console.log('Connected to the WatchPartyChannel');
        },

        disconnected() {
            console.log('Disconnected from the WatchPartyChannel');
        },

        received(data) {
            const newMessageHtml = `
                <div class="flex-shrink-0 mt-4">
                    <img src="${data.user_avatar || 'default_avatar.png'}" alt="${data.user_name}" class="rounded-full w-10 h-10">
                </div>
                <div class="flex-1">
                    <div class="flex items-center space-x-2">
                        <strong class="text-white">${data.user_name}</strong>
                        <span class="text-gray-500 text-sm">${data.timestamp}</span>
                    </div>
                    <p class="text-gray-300 mt-1 pb-2 border-b border-gray-700">${data.body}</p>
                </div>
            `;

            messagesDiv.insertAdjacentHTML('beforeend', newMessageHtml);
            scrollToBottom(); // Scroll to the bottom after adding a new message
        }
    });
});