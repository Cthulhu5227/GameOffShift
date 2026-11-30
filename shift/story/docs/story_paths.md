# Story Paths

Where every path through the story mode week currently leads. Last updated 2026-11-29.

The week is defined in `story/data/the_week.tres`. Each day is a `ShiftData` in `story/data/`, and the endings are in `story/endings/`.

```mermaid
flowchart TD
    START([Start Story]) --> M1

    subgraph LEGEND["Key"]
        direction LR
        K1["Written"]:::done
        K2["TODO: still to write"]:::todo
        K3(["Ending"]):::ending
    end

    subgraph MON_DAY["Monday: tutorial, young Kevin (6 required picks, quota 2, karma off)"]
        M1["Balloon<br/>(must play The Chariot)"]:::done
        M1 --> M2["Math Test"]:::done
        M2 --> M3["Cookie Jar"]:::done
        M3 --> M4["Get a Pet"]:::done
    end

    M4 --> DM1[/"DM cutscene"/]
    DM1 --> TUE

    subgraph TUE_DAY["Tuesday: high-school Kevin (5 fates, hand 4, quota 1)"]
        TUE["Mountain Biking"]:::done
        TUE -->|"The Fool played<br/>(forced FAIL)"| DEATH{{"Kevin dies<br/>day ends immediately"}}
        TUE -->|"any other card<br/>(normal success/fail)"| T2["Sports Team"]:::done
        T2 --> T3["Bullied"]:::done
        T3 --> T4["First Date<br/>flag: tuesday_first_date"]:::done
        T4 --> T5["Best Friend<br/>flag: tuesday_best_friend"]:::done
    end

    DEATH --> ENDDAY["<b>Ending Day</b> (glitched intro)<br/>1 fate · hand = Death only"]:::done
    ENDDAY --> BAD(["Bad Ending"]):::ending
    BAD --> MENU1([Main Menu])

    T5 --> DM2[/"DM cutscene"/]
    DM2 --> WEDQ

    subgraph WED_DAY["Wednesday: young adult Kevin (5 fates on every path, hand 7, quota 1)"]
        WEDQ{"which Tuesday<br/>fates worked?"}

        WEDQ -->|"date yes, friend yes"| W1["Get Married<br/>flag: wednesday_married"]:::done
        W1 --> W1B["Hang Out With Your Friend"]:::done
        W1B --> W1_UNI["Gets into University"]:::done
        W1_UNI --> W1_MOVE["Moves Out"]:::done
        W1_MOVE --> W1_TRIP["Trip Abroad"]:::done

        WEDQ -->|"date yes, friend no"| W2["Get Married<br/>flag: wednesday_married"]:::done
        W2 --> W2B["Meet a Friend"]:::done
        W2B --> W2_UNI["Gets into University"]:::done
        W2_UNI --> W2_MOVE["Moves Out"]:::done
        W2_MOVE --> W2_TRIP["Trip Abroad"]:::done

        WEDQ -->|"date no, friend yes"| W3["Go On a Date"]:::done
        W3 --> W3B["Hang Out With Your Friend"]:::done
        W3B --> W3_UNI["Gets into University"]:::done
        W3_UNI --> W3_MOVE["Moves Out"]:::done
        W3_MOVE --> W3_TRIP["Trip Abroad"]:::done

        WEDQ -->|"date no, friend no"| W4_DATE["Go On a Date (retry)<br/>flag: wednesday_new_date"]:::todo
        W4_DATE --> W4_FRIEND["Meet a Friend (retry, pickup basketball)<br/>flag: wednesday_new_friend"]:::done
        W4_FRIEND --> W4_UNI["Gets into University"]:::done
        W4_UNI --> W4_MOVE["Moves Out"]:::done
        W4_MOVE --> W4_TRIP["Trip Abroad"]:::done
    end

    W1_TRIP --> THUQ
    W2_TRIP --> THUQ
    W3_TRIP --> THUQ
    W4_TRIP --> RETRYQ{"Wednesday's Go On a Date AND<br/>Meet a Friend both failed?"}
    RETRYQ -->|"no (either worked)"| THUQ
    RETRYQ -->|"yes"| TA1

    subgraph THU_ALONE["Alone Thursday (4 fates, all forced FAIL, pick 3 cards, quota 0)"]
        TA1["Part 1: nothing is going well"]:::done --> TA2["Part 2: outside the bank"]:::done
        TA2 --> TA3["Part 3: face to face with the cops"]:::done
        TA3 --> TA4["Part 4: years in prison<br/>The Devil is handed over and must be played"]:::done
    end

    TA4 --> EVILDAY["<b>Ending Day</b> (glitched intro)<br/>1 fate · 3 random cards"]:::todo
    EVILDAY --> EVIL(["Evil Ending"]):::ending
    EVIL --> MENU3([Main Menu])

    subgraph THU_DAY["Thursday (5 fates on every path, hand 7, quota 1)"]
        THUQ{"Tuesday's case<br/>+ married on Wednesday?"}

        THUQ -->|"date yes, friend yes, married"| H1["New married fate<br/>both_married_1"]:::todo
        H1 --> H1B["Hang Out With Your Friend<br/>both_married_2"]:::done
        H1B --> H1_S1["Parent Gets Sick"]:::todo
        H1_S1 --> H1_S2["Lottery Ticket"]:::todo
        H1_S2 --> H1_S3["Have Children<br/>flag: thursday_children"]:::done

        THUQ -->|"date yes, friend yes, not married"| H2["Get Married<br/>both_unmarried_1"]:::done
        H2 --> H2B["Hang Out With Your Friend<br/>both_unmarried_2"]:::done
        H2B --> H2_S1["Parent Gets Sick"]:::todo
        H2_S1 --> H2_S2["Lottery Ticket"]:::todo
        H2_S2 --> H2_S3["Running Into an Old Friend"]:::todo

        THUQ -->|"date yes, friend no, married"| H3["New married fate<br/>date_only_married_1"]:::todo
        H3 --> H3B["Meet a Friend<br/>date_only_married_2"]:::done
        H3B --> H3_S1["Parent Gets Sick"]:::todo
        H3_S1 --> H3_S2["Lottery Ticket"]:::todo
        H3_S2 --> H3_S3["Have Children<br/>flag: thursday_children"]:::done

        THUQ -->|"date yes, friend no, not married"| H4["Get Married<br/>date_only_unmarried_1"]:::done
        H4 --> H4B["Meet a Friend<br/>date_only_unmarried_2"]:::done
        H4B --> H4_S1["Parent Gets Sick"]:::todo
        H4_S1 --> H4_S2["Lottery Ticket"]:::todo
        H4_S2 --> H4_S3["Running Into an Old Friend"]:::todo

        THUQ -->|"date no, friend yes"| H5["Go On a Date<br/>friend_only_1"]:::done
        H5 --> H5B["Hang Out With Your Friend<br/>friend_only_2"]:::done
        H5B --> H5_S1["Parent Gets Sick"]:::todo
        H5_S1 --> H5_S2["Lottery Ticket"]:::todo
        H5_S2 --> H5_S3["Running Into an Old Friend"]:::todo

        THUQ -->|"date no, friend no<br/>(a Wednesday retry worked)"| H6["Go On a Date (retry)<br/>alone_1 · flag: thursday_new_date"]:::done
        H6 --> H6B["Meet a Friend (retry)<br/>alone_2 · flag: thursday_new_friend"]:::done
        H6B --> H6_S1["Parent Gets Sick"]:::todo
        H6_S1 --> H6_S2["Lottery Ticket"]:::todo
        H6_S2 --> H6_S3["Running Into an Old Friend"]:::todo
    end

    H1_S3 --> FRI
    H2_S3 --> FRI
    H3_S3 --> FRI
    H4_S3 --> FRI
    H5_S3 --> FRI
    H6_S3 --> RETRYQ2{"Thursday's Go On a Date AND<br/>Meet a Friend both failed?"}
    RETRYQ2 -->|"no (either worked)"| FRI
    RETRYQ2 -->|"yes"| FA1

    subgraph FRI_ALONE["Alone Friday (4 fates, all forced FAIL, pick 3 cards, quota 0)"]
        FA1["Part 1"]:::todo --> FA2["Part 2"]:::todo
        FA2 --> FA3["Part 3"]:::todo
        FA3 --> FA4["Part 4<br/>Death is handed over and must be played"]:::todo
    end

    FA4 --> BADDAY["<b>Ending Day</b> (glitched intro)<br/>1 fate · 3 random cards"]:::todo
    BADDAY --> BAD2(["Bad Ending"]):::ending
    BAD2 --> MENU4([Main Menu])

    FRI["<b>Friday</b> (placeholder)<br/>Stuck Cat · Lost Wallet"]:::todo
    FRI --> SAT["<b>Saturday</b> (placeholder)<br/>Stuck Cat · Lost Wallet"]:::todo
    SAT --> SUN["<b>Sunday</b> (placeholder)<br/>Stuck Cat · Lost Wallet"]:::todo
    SUN --> MENU2([Main Menu<br/>no ending shown])

    DIV(["Divine Ending<br/>(not reachable yet)"]):::unused
    GOOD(["Good Ending<br/>(not reachable yet)"]):::unused

    classDef done fill:#d8f0dc,stroke:#2e7d32,color:#111
    classDef todo fill:#fff1c7,stroke:#c99700,stroke-dasharray:5 3,color:#111
    classDef ending fill:#e8def8,stroke:#5e35b1,color:#111
    classDef unused fill:#eeeeee,stroke:#888,stroke-dasharray:5 5,color:#555
```

Green boxes are written, amber dashed boxes still need writing, and grey dashed endings exist but no path reaches them yet.

## Where things stand

### Written
- **Monday:** all four tutorial fates.
- **Tuesday:** all five fates, including The Fool death on Mountain Biking and the Ending Day fate (Death only) that follows it.
- **Wednesday:** every fate except the Alone path's Go On a Date retry (`wednesday/alone_go_on_date.tres`).
- **Alone Thursday:** all four parts, ending with The Devil.
- **Thursday:** the fates copied from Wednesday: Get Married, Hang Out With Your Friend, Meet a Friend, Go On a Date, and both Alone path retries (Go On a Date uses the friend-only date text).

### Still to write
- **Wednesday:** the Alone path's Go On a Date retry (`wednesday/alone_go_on_date.tres`).
- **Thursday:**
  - `both_married_1` and `date_only_married_1`: a new fate for each married path.
  - Parent Gets Sick, Lottery Ticket and Running Into an Old Friend.
  - The Thursday memo (`intro_text` in `thursday.tres`).
- **Alone Thursday:** its memo (`intro_text` in `thursday_alone.tres`).
- **Evil end day:** its single fate (`evil_end_day_fate.tres`).
- **Alone Friday:** all four parts, its memo, and the Bad end day fate (`bad_end_day_fate.tres`).
- **Friday to Sunday:** placeholders with Stuck Cat and Lost Wallet and the copied "first shift" memo.
- **Memos:** Tuesday and Wednesday still use the placeholder "Welcome to your first shift..." text.

### How the paths work
- **Tuesday:** The Fool on Mountain Biking forces a fail and Kevin dies. Tuesday stops there, then the glitched Ending Day, the Bad Ending and the main menu follow. Any other card on Mountain Biking is a normal fate. Tuesday's hand is 4 cards for 5 fates, so one fate always goes without a card.
- **Wednesday:** Tuesday's First Date (`tuesday_first_date`) and Best Friend (`tuesday_best_friend`) flags pick Wednesday's two path fates. A fate that never happened counts as failed. Every path then gets Gets into University, Moves Out and Trip Abroad. These are the same three files on every path; the diagram draws them four times only to show each path in full.
- **Thursday:** follows Wednesday's case, plus whether Get Married worked (`wednesday_married`), giving six paths. Every path gets its two path fates, then Parent Gets Sick and Lottery Ticket. The last fate is Have Children if Kevin is married, and Running Into an Old Friend if not.
- **The Alone path's second chances:**
  - With no date and no friend from Tuesday, Wednesday's path fates are Go On a Date and Meet a Friend.
  - If both fail, the Alone Thursday replaces the rest of the week, then the Evil end day and the Evil Ending.
  - If either works, Thursday's Alone path retries them once more (`thursday_new_date`, `thursday_new_friend`).
  - If both of those fail, the Alone Friday replaces Friday to Sunday, then the Bad end day and the Bad Ending.
- **Endings:** Divine and Good can't be reached yet, and Sunday returns to the main menu without showing an ending.
- **Karma:** tracked from Tuesday on, but nothing branches on it yet. Monday has karma turned off.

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
| Force the player to play a specific card, even one they didn't pick | Set **Granted Card** (puts it in the hand when the fate opens) and **Required Card** (only it can be played) to that card | The fate's `.tres`, under Basic Info |

## Files

- Week order: `story/data/the_week.tres`
- Days: `story/data/monday.tres` … `sunday.tres`, plus `ending_day.tres`
- Tuesday's fates: `scenarios/data/story/tuesday/`
- Wednesday's fates (including the Alone second chances): `scenarios/data/story/wednesday/`
- Thursday's fates: `scenarios/data/story/thursday/`
- Alone Thursday: `story/data/thursday_alone.tres`, fates in `scenarios/data/story/thursday_alone/`
- Evil end day: `story/data/evil_end_day.tres`, fate in `scenarios/data/story/evil_end_day_fate.tres`
- Alone Friday: `story/data/friday_alone.tres`, fates in `scenarios/data/story/friday_alone/`
- Bad end day (after Alone Friday): `story/data/bad_end_day.tres`, fate in `scenarios/data/story/bad_end_day_fate.tres`
- The branches after Wednesday: inside `story/data/the_week.tres` (open it in the Inspector and expand `beats`)
- Ending Day's fate: `scenarios/data/story/ending_day_fate.tres`
- Endings: `story/endings/divine_ending.tscn`, `good_ending.tscn`, `bad_ending.tscn`, `evil_ending.tscn`
- Fates in `scenarios/data/story/` are never drawn in Endless mode. Only files sitting directly in `scenarios/data/` are.
