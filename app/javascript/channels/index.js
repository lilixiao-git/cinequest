// Import all the channels to be used by Action Cable
import "./watch_party_channel"
import "channels" // Ensure channels are properly imported

const channels = require.context('.', true, /_channel\.js$/);
channels.keys().forEach(channels);
