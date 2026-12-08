# Semantic review: blockers and repair scope

The review must distinguish required behavior from an implementation's choice of
mechanism. The prompt policy is defined by `blocking_review_policy()` in
`review_specification.py`. It guides semantic judgment; it is not a deterministic
natural-language verifier, and pointer validation does not establish that a
claim is correct.

## What justifies a blocker

Read the authoritative request, locked rules, shared events, owning contracts,
wiring and verification definitions together. A finding must identify:

1. The applicable obligation and exact conflict or missing decision.
2. Its observable, ownership, progress or priority consequence.
3. The smallest necessary correction and the layer that must change.

A contradiction can be blocking even if a programmer could guess which clause
was intended. An ambiguity must leave materially different behaviors permitted
by **all** existing clauses, with an explanation of why a choice matters.
An example implementation that violates an existing requirement is not evidence
that the requirement is missing. An impossibility claim must explain why the
constraints cannot be implemented together.

Missing duplicate prose, a named register, a preferred counter algorithm, an
extra feedback wire, or an `update_events.every_clock` entry alone is insufficient
when the required behavior is already determinate and implementable. The
contract's event descriptions are not automatically an exhaustive RTL transition
table. Conversely, an explicit restriction on allowed updates can conflict with
required progress; the reviewer must cite it, not assume an unlisted update can
override that restriction. Essential timing, ownership, reset, progress and
simultaneous-event decisions remain required.

| Example | Review treatment | Correction scope if needed |
| --- | --- | --- |
| A timed action has an exact required edge, but no counter encoding is prescribed | Implementation freedom; absence of the encoding alone is not blocking | None |
| Required state cannot progress under an explicit restriction allowing updates only after that progress has occurred | Cite the restriction and unreachable lifecycle | Architecture if the contract can be corrected under unchanged rules |
| A periodic action has no defined first boundary, and different startup phases remain allowed | Explain the observable ambiguity and missing choice | System if the locked behavior must be completed |
| A module contract says two cycles where the locked rule requires one | Correct the contract to obey the locked rule | Architecture |
| Locked rules or expected results require incompatible observable behavior | Identify the conflicting clauses and necessary correction | System |
| A check cannot distinguish its claimed behavior using its bindings | Identify the missing observation and resulting blind spot | Architecture when bindings/instrumentation can satisfy unchanged expectations |

## Scope follows the correction

A system rule can be evidence for an architecture finding. Its citation does not
make a system repair necessary. Use architecture scope when contract, wiring or
binding changes can satisfy the unchanged locked system. Do not change a locked
requirement just to accommodate a contradictory implementation contract.

Use system scope when the necessary correction changes or completes locked
behavior, shared event conditions or verification expected results. Name the
locked clause that must change and explain why an architecture-only correction
cannot suffice. Split independent issues needing different layers. Scope still
comes from the review verdict; the frontend does not rewrite it from reference
locations or keywords.

## Current refresh case

The saved controller specifies its first deadline at `E0+tREFI`, subsequent
deadlines independent of REF commits, continued deadlines while stalled, and
the end of exclusion at `E+tRFC`. Its refresh contract owns the deadline and
service state but has no separate `every_clock` entry. This omission alone does
not establish that refresh cannot progress: an implementation that never reaches
those boundaries violates existing timing requirements.

The reviewer must decide whether there is a separate contradiction or essential
behavioral ambiguity after considering those clauses together. If the remaining
need is to explain how the owning contract fulfills the already fixed boundaries,
that is a candidate architecture clarification. A system repair needs a reason
to change the locked behavior itself. Neither outcome is selected automatically.

An offline experiment added one explanatory contract entry and compiled the
result without changing the locked system. This is evidence that such a local
edit is expressible, not proof that it is necessary, sufficient or implemented
correctly by RTL. The original artifact was not edited or approved by that
experiment.

## Keep the evidence and gate

Reassess carried findings explicitly under the same criteria. Earlier approval
does not refute a finding, and earlier rejection does not prove it. A reviewer
may resolve an unsupported allegation against the unchanged artifact, with a
current explanation and references. Unresolved findings stay linked in the
ledger and block approval. Readiness, external agreement, reference validation
and the one-cycle repair limit remain in force.

The offline tests include manually encoded timing examples, deliberately missing
decisions and contradictory restrictions, lossless prompt evidence, routing and
ledger/gate checks. These examples do not parse arbitrary prose or run the target
RTL. Live reviewer consistency and any target behavioral verification require
separate execution.
