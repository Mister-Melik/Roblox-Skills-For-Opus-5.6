---
name: rbxkit-design
description: "Develop or critique Roblox mechanics, gameplay, progression, world direction and moment-to-moment feel. Preserve the creator’s goals and the project’s own identity."
---

# Design for the intended player

1. Infer the promise from the brief and playable behavior. Separate explicit constraints, established conventions and guesses. Preserve what already works. For a new idea, explore materially different interpretations of the desired experience before choosing an implementation. Ask about unresolved tradeoffs only when they change the outcome.
2. Describe the decision from the player's point of view. What can they perceive, what can they try, what changes, how do they know, what can they do differently next time? For expressive or social play, examine authorship, agency, safety and the response of other people. Do not manufacture a currency, win condition or tutorial to fill a perceived gap.
3. Trace a first visit, a recovered mistake and a practiced return. Map consequential verbs and timing. Include waiting, attention shifts, camera travel, input burden and information available before committing. Identify any intended ambiguity. Test whether better information, faster response or more room for expression would address the complaint before adding content.
4. Use the [critique methods](references/critique.md) only where there is uncertainty. Prototype the smallest reversible difference in the current architecture. Compare at gameplay scale using the same route and target device. Preserve accessibility, performance and an alternative way to perceive essential information. Keep the strongest option, record the tradeoff and remove temporary experiments.
5. Use rbxkit-playtest to test the prediction. Pass actual timings to rbxkit-effects, view constraints to rbxkit-camera and progression observations to rbxkit-economy. Reassess adjacent systems after changes. State where taste or real player testing remains decisive.
