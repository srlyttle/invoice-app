# Social post — the "before I build" phase

Ready to paste into LinkedIn (plain text — no markdown symbols in the post body). Tweak the voice
to taste. Alt hooks and optional hashtags below the main post.

---

## Main post

Before I wrote a single line of code, I spent a full session not building.

I'm making AutoQuote — an estimating and invoicing tool for freelancers and trades, and a way for me to go deep on event-driven AWS.

The tempting move is to open the editor and start typing. I didn't. The most expensive bugs are the ones you design in on day one, so the first session was spent getting the thinking right instead.

Here's what "getting ready" actually meant:

1. A problem brief before anything else. Who has the problem, what's actually broken, and just as importantly, what I'm deliberately not building. The why before the how.

2. The architecture, drawn three ways — the request flow, the AWS infrastructure, and the data model. Drawing it surfaced the decision that mattered most.

3. That decision: an estimate and an invoice are not the same thing. An estimate wins the work. An invoice gets you paid. Different lifecycles, different rules, and one signed estimate can produce many invoices. Modelling them as one "document" would have been a brutal retrofit six weeks in. Almost free to get right now.

4. A build plan cut into small, bounded slices — each with explicit "done" criteria. Small enough to fully understand before moving to the next.

5. A written workflow so I build one slice at a time, inspect both the code and the infrastructure at every step, and never accept something that works but I can't explain.

6. Config for my AI coding agent so it builds at my pace, not ahead of it. The point is to learn the system, not to be handed a black box that happens to run.

Engineers tend to jump straight to code. Founders tend to jump straight to features. Both fail in the same place: nobody wrote down the problem.

None of this is heavy process. It's about half a day of thinking that turns "I'll figure it out as I go" into "I know exactly what I'm building and why."

Now the building starts. One slice at a time.

---

## Alternative opening hooks (swap in for line 1)

- "I could have started coding today. Instead I spent the day making sure I was building the right thing."
- "The fastest way to waste six weeks is to start building in the first hour."
- "Everyone shows the code. Almost no one shows the thinking that comes before it. Here's mine."

---

## Optional hashtags (pick a few, don't stack them all)

#buildinpublic #softwareengineering #aws #systemdesign #startups #productmanagement #indiehackers

---

## Notes for you
- LinkedIn rewards a strong first line — it's the only part shown before "see more." All four hooks
  are written to earn the click.
- If you want a visual: the three diagrams (architecture / system design / ERD) make a natural
  carousel, one per slide, with the estimate-vs-invoice ERD as the standout. That turns this from a
  text post into a scroll-stopper and shows the actual artefacts, not just claims about them.
- Keep it honest to your style — trim anything that reads as too polished for your usual voice.
