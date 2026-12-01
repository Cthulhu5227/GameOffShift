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

    subgraph TUE_DAY["Tuesday: high-school Kevin (5 fates, hand 7, quota 1)"]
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

    H1_S3 --> FRIQ
    H2_S3 --> FRIQ
    H3_S3 --> FRIQ
    H4_S3 --> FRIQ
    H5_S3 --> FRIQ
    H6_S3 --> RETRYQ2{"Thursday's Go On a Date AND<br/>Meet a Friend both failed?"}
    RETRYQ2 -->|"no (either worked)"| FRIQ
    RETRYQ2 -->|"yes"| FA1

    FRIQ{"Friday: who does Kevin have?<br/>wife = married Wed or Thu<br/>friend = Best Friend or any Meet a Friend<br/>kids = Have Children worked"}

    FRIQ -->|"friend, no wife"| FF1
    FRIQ -->|"wife only"| FW1
    FRIQ -->|"wife + kids, no friend"| FK1
    FRIQ -->|"wife + friend, no kids"| FB1
    FRIQ -->|"wife + friend + kids"| FE1
    FRIQ -->|"no wife, no friend"| FA1

    subgraph FRI_FRIEND["Friday: just his friend (4 fates, pick 3 cards)"]
        FF1["Part 1"]:::todo --> FF2["Part 2"]:::todo
        FF2 --> FF3["Part 3"]:::todo
        FF3 --> FF4["Part 4<br/>Death handed over · always FAIL"]:::todo
    end

    subgraph FRI_WIFE["Friday: just his wife (4 fates, pick 3 cards)"]
        FW1["Part 1"]:::todo --> FW2["Part 2"]:::todo
        FW2 --> FW3["Part 3"]:::todo
        FW3 --> FW4["Part 4<br/>Death handed over · always FAIL"]:::todo
    end

    subgraph FRI_KIDS["Friday: his wife and kids (4 fates, pick 3 cards)"]
        FK1["Part 1"]:::done --> FK2["Part 2"]:::done
        FK2 --> FK3["Part 3"]:::done
        FK3 --> FK4["Part 4<br/>The High Priestess handed over · always SUCCEED"]:::done
    end

    subgraph FRI_BOTH["Friday: his wife and best friend (4 fates, pick 3 cards)"]
        FB1["Part 1"]:::todo --> FB2["Part 2"]:::todo
        FB2 --> FB3["Part 3"]:::todo
        FB3 --> FB4["Part 4<br/>The High Priestess handed over · always SUCCEED"]:::todo
    end

    subgraph FRI_ALL["Friday: friends, wife and kids (4 fates, pick 3 cards)"]
        FE1["Part 1"]:::done --> FE2["Part 2"]:::done
        FE2 --> FE3["Part 3"]:::done
        FE3 --> FE4["Part 4<br/>The World handed over · always SUCCEED"]:::done
    end

    subgraph FRI_ALONE["Alone Friday (4 fates, all forced FAIL, pick 3 cards)"]
        FA1["Part 1"]:::todo --> FA2["Part 2"]:::todo
        FA2 --> FA3["Part 3"]:::todo
        FA3 --> FA4["Part 4<br/>Death handed over · always FAIL"]:::todo
    end

    FF4 --> BAD3(["Bad Ending"]):::ending
    FW4 --> BAD3
    FK4 --> GOOD(["Good Ending"]):::ending
    FB4 --> GOOD
    FE4 --> DIV(["Divine Ending"]):::ending
    FA4 --> BADDAY["<b>Ending Day</b> (glitched intro)<br/>1 fate · 3 random cards"]:::todo
    BADDAY --> BAD2(["Bad Ending"]):::ending
    BAD2 --> MENU4([Main Menu])
    BAD3 --> MENU5([Main Menu])
    GOOD --> MENU6([Main Menu])
    DIV --> MENU7([Main Menu])

    classDef done fill:#d8f0dc,stroke:#2e7d32,color:#111
    classDef todo fill:#fff1c7,stroke:#c99700,stroke-dasharray:5 3,color:#111
    classDef ending fill:#e8def8,stroke:#5e35b1,color:#111
```

Green boxes are written, amber dashed boxes still need writing, and purple boxes are endings. Every ending is now reachable, and the story ends on Friday (Saturday and Sunday are no longer played).

## Where things stand

### Written
- **Monday:** all four tutorial fates.
- **Tuesday:** all five fates, including The Fool death on Mountain Biking and the Ending Day fate (Death only) that follows it.
- **Wednesday:** every fate except the Alone path's Go On a Date retry (`wednesday/alone_go_on_date.tres`).
- **Alone Thursday:** all four parts, ending with The Devil.
- **Friday:** the Everyone stream (The World) and the Wife and Kids stream (The High Priestess), all four parts each.
- **Thursday:** the fates copied from Wednesday (Get Married, Hang Out With Your Friend, Meet a Friend, Go On a Date, and both Alone path retries) and Have Children.

### Still to write
- **Wednesday:** the Alone path's Go On a Date retry (`wednesday/alone_go_on_date.tres`).
- **Thursday:**
  - `both_married_1` and `date_only_married_1`: a new fate for each married path. `both_married_1` currently holds a copy of the kids text.
  - Parent Gets Sick, Lottery Ticket and Running Into an Old Friend.
- **Evil end day:** its single fate (`evil_end_day_fate.tres`).
- **Friday:** three of the five ending streams (just his friend, just his wife, wife and best friend), in `scenarios/data/story/friday/`.
- **Alone Friday:** all four parts and the Bad end day fate (`bad_end_day_fate.tres`).

### How the paths work
- **Day memos:** every day from Tuesday on uses the same generic memo as Wednesday. Monday keeps its tutorial memo, and the glitched Ending Days have none.
- **Tuesday:** The Fool on Mountain Biking forces a fail and Kevin dies. Tuesday stops there, then the glitched Ending Day, the Bad Ending and the main menu follow. Any other card on Mountain Biking is a normal fate.
- **Wednesday:** Tuesday's First Date (`tuesday_first_date`) and Best Friend (`tuesday_best_friend`) flags pick Wednesday's two path fates. A fate that never happened counts as failed. Every path then gets Gets into University, Moves Out and Trip Abroad. These are the same three files on every path; the diagram draws them four times only to show each path in full.
- **Thursday:** follows Wednesday's case, plus whether Get Married worked (`wednesday_married`), giving six paths. Every path gets its two path fates, then Parent Gets Sick and Lottery Ticket. The last fate is Have Children if Kevin is married, and Running Into an Old Friend if not.
- **Friday:** the last day. Which stream plays depends on three combined flags, worked out from everything before:
  - `has_wife`: Get Married worked on Wednesday (`wednesday_married`) or Thursday (`thursday_married`).
  - `has_friend`: Tuesday's Best Friend worked, or any Meet a Friend fate on Wednesday or Thursday did, including the Alone retries. Running Into an Old Friend doesn't count.
  - `has_kids`: Have Children worked (`thursday_children`).
  - Each stream has 4 fates and a 3-card pick. Parts 1 to 3 roll normally. Once they're done, the card picker opens again offering only the stream's card (**Final Card Pick** on the day), then Part 4 appears on the map. That card is the only one that can be played, and its result is fixed. The story then goes straight to the ending.

  | Kevin has | Final card | Part 4 | Ending |
  |---|---|---|---|
  | Friend, no wife | Death | Always fails | Bad |
  | Wife only | Death | Always fails | Bad |
  | Wife and kids, no friend | The High Priestess | Always succeeds | Good |
  | Wife and friend, no kids | The High Priestess | Always succeeds | Good |
  | Wife, friend and kids | The World | Always succeeds | Divine |
  | No wife, no friend | Death (Alone Friday, all 4 parts fail) | Always fails | Bad end day, then Bad |
- **The Alone path's second chances:**
  - With no date and no friend from Tuesday, Wednesday's path fates are Go On a Date and Meet a Friend.
  - If both fail, the Alone Thursday replaces the rest of the week, then the Evil end day and the Evil Ending.
  - If either works, Thursday's Alone path retries them once more (`thursday_new_date`, `thursday_new_friend`).
  - If both of those fail, the Alone Friday plays, then the Bad end day and the Bad Ending.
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
| Branch on a summary of several fates | Use a combined flag (`has_wife`, `has_friend`, `has_kids`) as a StoryBranch `flag` or in Required Flags. Edit which fates feed each one in `COMBINED_FLAGS` | `core/game_state.gd` |
| Force the player to play a specific card, even one they didn't pick | Set **Granted Card** (puts it in the hand when the fate opens) and **Required Card** (only it can be played) to that card | The fate's `.tres`, under Basic Info |

## Files

- Week order: `story/data/the_week.tres`
- Days: `story/data/monday.tres` … `thursday.tres`, plus `ending_day.tres`. Friday is one of the `story/data/friday_*.tres` streams (`friday.tres`, `saturday.tres` and `sunday.tres` are no longer used)
- Tuesday's fates: `scenarios/data/story/tuesday/`
- Wednesday's fates (including the Alone second chances): `scenarios/data/story/wednesday/`
- Thursday's fates: `scenarios/data/story/thursday/`
- Alone Thursday: `story/data/thursday_alone.tres`, fates in `scenarios/data/story/thursday_alone/`
- Evil end day: `story/data/evil_end_day.tres`, fate in `scenarios/data/story/evil_end_day_fate.tres`
- Friday ending streams: `story/data/friday_friend_only.tres`, `friday_wife_only.tres`, `friday_wife_kids.tres`, `friday_wife_friend.tres`, `friday_everyone.tres`, fates in `scenarios/data/story/friday/`
- Alone Friday: `story/data/friday_alone.tres`, fates in `scenarios/data/story/friday_alone/`
- Bad end day (after Alone Friday): `story/data/bad_end_day.tres`, fate in `scenarios/data/story/bad_end_day_fate.tres`
- The branches after Wednesday: inside `story/data/the_week.tres` (open it in the Inspector and expand `beats`)
- Ending Day's fate: `scenarios/data/story/ending_day_fate.tres`
- Endings: `story/endings/divine_ending.tscn`, `good_ending.tscn`, `bad_ending.tscn`, `evil_ending.tscn`
- Fates in `scenarios/data/story/` are never drawn in Endless mode. Only files sitting directly in `scenarios/data/` are.
