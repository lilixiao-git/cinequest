// Import all the channels to be used by Action Cable
// app/javascript/channels/index.js
import 'channels/watch_party_channel';
const channels = import.meta.globEager('./**/_channel.js');