# State diagrams

The states a focus session and a routine go through, and what moves them from one to the next.

<!-- TODO list from the handover checklist. Delete this section when the page is done. -->

## TODO

### Diagrams (Mermaid `stateDiagram-v2`)

- [ ] Focus session: idle → running → on a break → running → ended (time up / stopped / emergency unlock). Also: app closed or phone restarted while running
- [ ] Routine: not started → running → done / ended early (End routine) / emergency unlock

### What they explain

- [ ] When apps are blocked and when they're not
- [ ] What is saved at each end state (end reason, unlocks)
- [ ] Next to the focus diagram: the state machine the clients proposed in their brief (05), and what we did differently and why
