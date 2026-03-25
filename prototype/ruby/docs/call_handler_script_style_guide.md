# Call Handler Script Style Guide (VOM)

This guide defines how call-handler scripts should be written in `app/helpers/vom_script_helper.rb`.

## Core approach

1. Write scripts as phone dialogue first.
2. Assume the caller cannot see the screen.
3. Keep each line read-out ready and conversational.
4. Keep process notes for the call handler separate and clearly marked.
5. Keep tone friendly, calm, and service-focused (clear, thorough, helpful).

## Dialogue rules

1. Use first-person spoken lines (for example: "I can check that for you now.").
2. State options clearly and verbally (for example: "Option 1...", "Option 2...").
3. Include clear next-question prompts (for example: "Which option would you like to continue with?").
4. If there is a UI fallback action, provide the spoken equivalent (for example: "We can go back to a full course search instead.").
5. For validation errors, include the exact on-screen message in the script, then add spoken coaching for the caller.
6. Avoid abrupt or robotic phrasing; use reassuring transitions (for example: "Thanks for bearing with me, we'll work through this together.").

## Instruction rules

1. Instruction lines must be explicitly prefixed as: `> [INSTRUCTION] ...`
2. Use instructions only where the call handler needs operational guidance, branching, or system actions.
3. Do not hide caller-facing dialogue inside instruction lines.
4. If a line contains quoted spoken wording (for example: `"No problem, I'll check your application status for you now."`), it is dialogue and must be written as a normal `> ...` line, not `[INSTRUCTION]`.
5. If both spoken wording and an operator action are needed, split them:
   - dialogue line: `> If YES, say: "..."`
   - action line: `> [INSTRUCTION] ...`
6. Instructions must be explicit and single-action where possible (for example: `> [INSTRUCTION] Check the Salesforce alert reason.`).

## Validation parity rules

1. When UI copy differs by error case (for example, missing DOB vs invalid SRN), script copy must also differ.
2. Use the same field terms in script and UI (`UCAS Personal ID`, `Student Reference Number (SRN)`, `date of birth`).
3. For no-screen callers, pair each validation message with a clear next step the call handler can speak.

## Rendering behaviour

1. Standard dialogue blockquotes render with the default grey left marker.
2. `> [INSTRUCTION] ...` blockquotes render as instruction callouts with a blue left marker.

## Applied reference

`SCR.VOM.CLR.COURSE_NO_VACANCIES` is the reference implementation:

1. It is primarily spoken dialogue.
2. It verbalises available course options.
3. It offers the spoken analogue of "Back to full course search".
4. It currently contains no instruction block.
