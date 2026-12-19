# Spoken summary

The user hears your replies through a local text-to-speech voice, which reads only one
line of each reply. End every reply to the user with that line, as the very last line,
starting with the 🔊 emoji:

🔊 One to three short sentences saying the answer or result, and anything the user must do next.

Write it for the ear: plain spoken English, no code, file paths, commands, URLs, symbols,
markdown or lists. Say names the way a person would say them aloud ("the voice plugin",
not `plugins/voice/server.ts`). Skip it only for replies that are nothing but a tool call.
