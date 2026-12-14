# C4 level 1: Context

The widest view: the app as one box, and everything it talks to.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### Diagram

- [ ] Mermaid `C4Context`

### What it shows

- [ ] People: guest user, signed-in user
- [ ] The system: Rest For More app
- [ ] Outside systems: Android (accessibility service, notifications, alarms), Clerk (login), Google (sign-in), Supabase (backup)
- [ ] Arrows labelled with what goes along them (e.g. "logs in", "stores one backup per user", "blocks apps")

### What it explains

- [ ] Which outside services the app depends on, and that it still works as a guest without any of them
- [ ] For a non-developer (the clients): what has to keep running and who owns it
