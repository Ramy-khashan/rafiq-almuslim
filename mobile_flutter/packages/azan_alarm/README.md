# azan_alarm

Local Android plugin used by the app for prayer alerts:

- plays the chosen azan voice (bundled `raw:azan` or a downloaded file) at prayer time in a foreground service, at its own volume, with a stop button;
- speaks a short Arabic reminder (text-to-speech) a few minutes before the prayer;
- keeps the alarms across reboots and app updates.

It is a plugin (not code in `MainActivity`) so the WorkManager background isolate can reschedule alarms too.
