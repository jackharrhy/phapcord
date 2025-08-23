# phapcord

just enough php and bash to implement a discord http (outgoing webhook) bot

- `commands.json` deifnes the interactions you want, basically the raw payload that discord will get, which lets you [register commands](https://discord.com/developers/docs/tutorials/upgrading-to-application-commands#registering-commands)
- `upload-commands.sh` is a tiny little script to read some env vars, and POST via curl to the discord api (either global if no args, or if you provide a guild id, just to one guild)
- `phapcord.php` the 'bot':
  - i assumed there would be the need for a library for the verification, but php has [`sodium_crypto_sign_verify_detached`](https://www.php.net/manual/en/function.sodium-crypto-sign-verify-detached.php) which does the thing
  - this file doesn't actually care about `commands.json`, its just assumed you have a handler in the switch case for what you describe in commands.json

and thats it

---

you might be asking, _why is this pinned at php 7.4.19 in the dockerfile? php 8 is a thing now_?

well... its because i want to use this on my university homepage / `.www` dir, which currently [is on that version](https://web.archive.org/web/20250823010030/https://www.cs.mun.ca/~jaharrhy/phap/info.php), and i can't upgrade it because i am a lowly dropout :')
