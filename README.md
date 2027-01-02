# Intervally

<!-- AI-assisted (Claude, Anthropic): text drafted by the author, edited with AI help. -->

## Why I built Intervally

Intervally is primarily for managing recurring tasks. Most apps sort by due date, so every task 4 days overdue looks the same. In Intervally, they don't. A weekly task that's 4 days late has missed more than half its cycle, while a monthly task has slipped by very little of its 30-day cycle. Intervally weighs each task against its own cycle, so at the same priority, the weekly one comes first. The same applies before the due date: with two tasks due in 4 days, the monthly one comes first, since less of its cycle remains.

I call this an urgency sort: it compares how far a task is from its due date with how often it recurs. This is why I built Intervally. I had seen only one app that did this, and it was discontinued several years ago.

## How it's organized

Picture a whiteboard with lines dividing it into columns, and a card for each task. In Intervally, the whiteboard is a Board, each column is a View, and the cards are Tasks. Within each column, cards sort themselves by priority, then urgency.

## How urgency works

Cards in each View are stacked in layers by priority, with priority 1 on top. Within a layer, they're sorted by urgency: the Due Ratio, which is days until due divided by cycle length. Lower is more urgent, and overdue tasks go negative. Completed one-time tasks drop to the bottom of the View.

| Task (same priority) | Due | Due Ratio |
|---|---|---|
| Weekly | 4 days late | -0.57 |
| Monthly (30 days) | 4 days late | -0.13 |
| Monthly (30 days) | in 4 days | 0.13 |
| Weekly | in 4 days | 0.57 |

One-time tasks are ranked like weekly tasks before the due date and daily tasks from then on, and a recurring task wins a tie.