# OS Concepts Interactive Tutor

An interactive, terminal-based quiz and revision tool for core **Operating Systems** concepts, written entirely in Bash. It mixes a built-in question bank with **randomly generated numerical exercises**, so every quiz is different. It checks your answers instantly, explains each solution, grades your performance and keeps a score history.

## Features

- **Four OS topics** (plus a *Mixed* mode that draws from all of them):
  - CPU Scheduling
  - Processes & Threads
  - Inter-Process Communication (IPC)
  - Synchronization & Deadlock
- **Three difficulty levels**: Easy (1 pt), Medium (2 pts), Hard (3 pts per question).
- **Two kinds of questions**:
  - **Multiple-choice questions** from a built-in bank (48 questions: 4 per topic per level). A question is never repeated within one quiz.
  - **Generated exercises** with random numbers, answered numerically or yes/no.
- **Instant feedback** with a step-by-step explanation after every question.
- **Quiz report** with a per-question breakdown, total score, percentage, letter grade (A+ to F) and per-topic advice.
- **Study notes**: a quick-revision cheat sheet for each topic.
- **Score history**: saved to `scores.csv`, with your last 10 attempts and average/best statistics.
- **Flexible quiz length**: 1 to 20 questions per quiz; type `q` at any time to stop early.
- Colored output, automatically disabled when the output is not a terminal.

## Generated exercises

| Topic | Example generated exercises |
|-------|-----------------------------|
| CPU Scheduling | Average waiting time under **FCFS**, **non-preemptive SJF** and **Round Robin** (random burst times and quantum) |
| Processes & Threads | Counting `fork()` outputs and child processes, counting threads created, **Amdahl's law** speedup |
| IPC | Minimum pipes for full bidirectional communication, time until a pipe or message queue becomes full and the writer blocks |
| Synchronization & Deadlock | Final semaphore value, minimum resources that guarantee deadlock freedom, **Banker's algorithm** safe-state check |

## Requirements

- **Bash 4.3 or newer** (uses associative arrays and namerefs)
- Standard Unix tools: `awk`, `sed`, `sort`, `seq`, `tail`, `date`
- A Linux or macOS terminal, or WSL / Git Bash on Windows

> **macOS note:** the default `/bin/bash` is version 3.2. Install a newer version with `brew install bash` and run the script with it.

## Installation and usage

```bash
# Clone the repository
git clone https://github.com/<your-username>/<your-repo>.git
cd <your-repo>

# Make the script executable
chmod +x os_tutor.sh

# Run it
./os_tutor.sh
```

Show the usage message:

```bash
./os_tutor.sh --help
```

## How to use

1. Enter your name when prompted.
2. Choose an option from the main menu:

   ```
   1) Start practice quiz
   2) Study notes (quick revision)
   3) View score history
   4) Help / How it works
   5) Exit
   ```

3. For a quiz, pick a **topic**, a **difficulty** and the **number of questions** (default 5).
4. Answer each question:
   - MCQ: enter `a`, `b`, `c` or `d`
   - Yes/No: enter `y` or `n`
   - Numerical: enter a number (round to 2 decimal places where asked)
   - Enter `q` to quit the quiz early
5. Read your report and the feedback on which topics to revise.

## Grading

| Percentage | Grade |
|-----------:|:-----:|
| 90% and above | A+ |
| 80% to 89% | A |
| 70% to 79% | B |
| 60% to 69% | C |
| 50% to 59% | D |
| below 50% | F |

The report also suggests whether to move up a level, stay, or go back to an easier one, and flags any topic where you scored below 60%.

## Score file format

Each finished quiz appends one line to `scores.csv`, created next to the script:

```
date,student,topic,level,score,max_score,percentage
2026-12-21 14:30,Ali,CPU Scheduling,EASY,4,5,80
```

## Project structure

```
.
├── os_tutor.sh    # The complete program
├── scores.csv     # Created automatically after your first quiz
└── README.md
```

## How it works (overview)

- **Question banks**: stored as Bash arrays of `|`-separated strings (question, four options, correct letter, explanation), one array per topic and difficulty level.
- **Generators**: functions named `gen_SCHED`, `gen_PROC`, `gen_IPC` and `gen_SYNC` build random problems, compute the correct answer and write a worked explanation.
- **Quiz loop**: for each question, there is a 50% chance of using the question bank and 50% of using a generator. If the bank is exhausted for that topic and level, a generator is used instead.
- **Checking numerical answers**: answers are accepted within a tolerance of 0.015 to allow for rounding.
- **Reporting**: results are tracked per question, summarized in a report and appended to `scores.csv`.

## Concepts covered

- Scheduling: FCFS, SJF, SRTF, Round Robin, priority and aging, convoy effect, Linux CFS/EEVDF, real-time policies
- Processes and threads: `fork`, `exec`, `wait`, zombies and orphans, copy-on-write, `clone`, threading models, Amdahl's law
- IPC: pipes, FIFOs, shared memory, message queues, signals, `PIPE_BUF`, `SIGPIPE`
- Synchronization: critical-section problem, semaphores, Peterson's solution, bounded buffer, dining philosophers, deadlock conditions, Banker's algorithm, livelock

## Possible improvements

- Add more questions to the built-in banks
- Add topics such as memory management and file systems
- Add a timed quiz mode
- Export results to a formatted report

## Author

**<Your Name>**
Operating Systems course project

## License

This project is released for educational purposes. Add a license of your choice (for example MIT) before publishing.
