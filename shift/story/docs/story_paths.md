# Story Paths

Where every path through the story mode week currently leads. Last updated 2026-11-23.

The week is defined in `story/data/the_week.tres`. Each day is a `ShiftData` in `story/data/`, and the endings are in `story/endings/`.

```mermaid
flowchart TD
    START([Start Story]) --> M1

    subgraph MON_DAY["Monday: tutorial, young Kevin (6 required picks, quota 2, karma off)"]
        M1["Balloon<br/>(must play The Chariot)"]
        M1 --> M2["Math Test"]
        M2 --> M3["Cookie Jar"]
        M3 --> M4["Get a Pet"]
    end

    M4 --> DM1[/"DM cutscene"/]
    DM1 --> TUE

    subgraph TUE_DAY["Tuesday: high-school Kevin (5 fates, hand 4, quota 1)"]
        TUE["Mountain Biking"]
        TUE -->|"The Fool played<br/>(forced FAIL)"| DEATH{{"Kevin dies<br/>day ends immediately"}}
        TUE -->|"any other card<br/>(normal success/fail)"| T2["Sports Team"]
        T2 --> T3["Bullied"]
        T3 --> T4["First Date<br/>flag: tuesday_first_date"]
        T4 --> T5["Best Friend<br/>flag: tuesday_best_friend"]
    end

    DEATH --> ENDDAY["<b>Ending Day</b> (glitched intro)<br/>1 fate · hand = Death only"]
    ENDDAY --> BAD(["Bad Ending"])
    BAD --> MENU1([Main Menu])

    T5 --> DM2[/"DM cutscene"/]
    DM2 --> WEDQ

    subgraph WED_DAY["Wednesday (4 fates, hand 7, quota 1)"]
        WEDQ{"which Tuesday<br/>fates worked?"}

        WEDQ -->|"date yes, friend yes"| W1["Date and Friend (TODO)"]
        W1 --> W1_UNI["Gets into University"]
        W1_UNI --> W1_MOVE["Moves Out"]
        W1_MOVE --> W1_TRIP["Trip Abroad"]

        WEDQ -->|"date yes, friend no"| W2["Date Only (TODO)"]
        W2 --> W2_UNI["Gets into University"]
        W2_UNI --> W2_MOVE["Moves Out"]
        W2_MOVE --> W2_TRIP["Trip Abroad"]

        WEDQ -->|"date no, friend yes"| W3["Friend Only (TODO)"]
        W3 --> W3_UNI["Gets into University"]
        W3_UNI --> W3_MOVE["Moves Out"]
        W3_MOVE --> W3_TRIP["Trip Abroad"]

        WEDQ -->|"date no, friend no"| W4["Alone (TODO)"]
        W4 --> W4_FRIEND["Second chance: New Friend<br/>flag: wednesday_new_friend"]
        W4_FRIEND --> W4_DATE["Second chance: New Date<br/>flag: wednesday_new_date"]
        W4_DATE --> W4_UNI["Gets into University"]
        W4_UNI --> W4_MOVE["Moves Out"]
        W4_MOVE --> W4_TRIP["Trip Abroad"]
    end

    W1_TRIP --> THU
    W2_TRIP --> THU
    W3_TRIP --> THU
    W4_TRIP --> RETRYQ{"new friend AND<br/>new date both failed?"}
    RETRYQ -->|"no (either worked)"| THU
    RETRYQ -->|"yes"| TA1

    subgraph THU_ALONE["Alone Thursday (4 fates, all forced FAIL, quota 0)"]
        TA1["Part 1 (TODO)"] --> TA2["Part 2 (TODO)"]
        TA2 --> TA3["Part 3 (TODO)"]
        TA3 --> TA4["Part 4 (TODO)"]
    end

    TA4 --> EVILDAY["<b>Ending Day</b> (glitched intro)<br/>1 fate (TODO) · 3 random cards"]
    EVILDAY --> EVIL(["Evil Ending"])
    EVIL --> MENU3([Main Menu])
    THU["<b>Thursday</b><br/>Stuck Cat · Lost Wallet"]
    THU --> FRI["<b>Friday</b><br/>Stuck Cat · Lost Wallet"]
    FRI --> SAT["<b>Saturday</b><br/>Stuck Cat · Lost Wallet"]
    SAT --> SUN["<b>Sunday</b><br/>Stuck Cat · Lost Wallet"]
    SUN --> MENU2([Main Menu<br/>no ending shown])

    DIV(["Divine Ending"]):::unused
    GOOD(["Good Ending"]):::unused

    classDef unused stroke-dasharray: 5 5,opacity:0.6
```

Dashed endings exist but no path reaches them yet.

## Where things stand

- **Tuesday is the five high-school Kevin fates** with a 4-card hand, so the player can't play a card on every fate.
- **Only one path ends the story early.** Playing The Fool on Mountain Biking (Tuesday) forces a fail and Kevin dies. Tuesday stops there, then the glitched Ending Day plays, then the Bad Ending, then the main menu. Any other card on Mountain Biking is a normal fate and Tuesday carries on.
- **Tuesday's two flags choose Wednesday's first fate.** First Date (`tuesday_first_date`) and Best Friend (`tuesday_best_friend`) record whether they succeeded. A fate that never happened counts as failed. Wednesday starts with the one fate that matches the player's combination, then the three fates everyone gets (Gets into University, Moves Out, Trip Abroad). University, Moves Out and Trip Abroad are the same files on every path; they're drawn four times only to show each path in full. Their text is still TODO, in `scenarios/data/story/wednesday/`.
- **Thursday to Sunday are identical placeholders.** Each has Stuck Cat and Lost Wallet and the same intro text. Wednesday has no placeholders: every player gets 4 fates (the three shared ones plus their combination fate) with a 7-card hand.
- **The Alone path gets a second chance.** Alone players also get New Friend and New Date on Wednesday (6 fates). If both fail, they skip the normal Thursday to Sunday and get the Alone Thursday instead: 4 fates that always fail whatever card is played. Then a glitched Ending Day, then the Evil Ending. If either retry works, the week carries on to the normal Thursday.
- **Divine and Good endings can't be reached.** Sunday returns to the main menu without showing an ending.
- **Karma is tracked from Tuesday on, but nothing branches on it yet.** Monday has karma turned off.

## How paths are built

| To do this | Use | Where |
|---|---|---|
| Fork on karma | `StoryBranch` with a `threshold`: `dark_beats` play at or below it, `light_beats` above | A beat in `the_week.tres` (or inside another branch) |
| Fork on a fate's result | `StoryBranch` with `flag` set: `light_beats` play if that fate succeeded, `dark_beats` if it failed or never happened | Same as above |
| More than two paths | Nest a `StoryBranch` inside another branch's beats list | Same as above |
| Track a fate's result | Set **Story Flag** on the fate | The fate's `.tres`, under Basic Info |
| Only show a fate if earlier fates went a certain way | Add entries to **Required Flags** on the fate: flag name → `true` (succeeded) or `false` (failed or never happened). Every entry must match. Leave it empty for a fate that always shows up | The fate's `.tres`, under Basic Info. List the fate in the day as normal; it's skipped when it doesn't match |
| End the story | Put an ending scene (`story/endings/*.tscn`) in the beats. The story stops after it and returns to the menu | Any beats list |
| Cut a day short from a specific card on a fate | `StoryDetourEffect` in that fate's Card Outcome for the card, with the beats to play instead | The fate's `.tres`, under Outcomes |
| Rig a whole fate to always succeed or fail, whatever card is played | Set **Forced Result** on the fate to Always Succeed or Always Fail | The fate's `.tres`, under Basic Info |
| Rig a card on a fate to always succeed or fail | `ForceResultEffect` in that fate's Card Outcome | The fate's `.tres`, under Outcomes |

## Files

- Week order: `story/data/the_week.tres`
- Days: `story/data/monday.tres` … `sunday.tres`, plus `ending_day.tres`
- Tuesday's fates: `scenarios/data/story/tuesday/`
- Wednesday's fates (including the Alone second chances): `scenarios/data/story/wednesday/`
- Alone Thursday: `story/data/thursday_alone.tres`, fates in `scenarios/data/story/thursday_alone/`
- Evil end day: `story/data/evil_end_day.tres`, fate in `scenarios/data/story/evil_end_day_fate.tres`
- The branches after Wednesday: inside `story/data/the_week.tres` (open it in the Inspector and expand `beats`)
- Ending Day's fate: `scenarios/data/story/ending_day_fate.tres`
- Endings: `story/endings/divine_ending.tscn`, `good_ending.tscn`, `bad_ending.tscn`, `evil_ending.tscn`
- Fates in `scenarios/data/story/` are never drawn in Endless mode. Only files sitting directly in `scenarios/data/` are.
