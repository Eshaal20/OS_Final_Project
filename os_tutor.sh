#!/usr/bin/env bash

# paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCORE_FILE="$SCRIPT_DIR/scores.csv"

# colours
if [[ -t 1 ]]; then
    RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; BLUE=$'\e[34m'
    CYAN=$'\e[36m'; BOLD=$'\e[1m'; RESET=$'\e[0m'
else
    RED=""; GREEN=""; YELLOW=""; BLUE=""; CYAN=""; BOLD=""; RESET=""
fi

# topics and levels
TOPICS=("CPU Scheduling" "Processes & Threads" "Inter-Process Communication" "Synchronization & Deadlock")
TOPIC_KEYS=("SCHED" "PROC" "IPC" "SYNC")
LEVELS=("EASY" "MEDIUM" "HARD")
POINTS_FOR=(1 2 3)

# score tracking arrays
STUDENT=""
declare -A USED=()
R_TOPIC=(); R_TYPE=(); R_RESULT=(); R_POINTS=()

Q_TYPE=""; Q_TEXT=""; Q_ANS=""; Q_EXPLAIN=""; Q_OPTS=()

# question banks
SCHED_EASY=(
"Which scheduling algorithm runs processes strictly in order of arrival?|Round Robin|FCFS|SJF|Priority|b|FCFS (First-Come, First-Served) runs processes in the order they enter the ready queue."
"Which of these is a PREEMPTIVE scheduling algorithm?|FCFS|Non-preemptive SJF|Round Robin|None of these|c|Round Robin preempts the running process when its time quantum expires."
"Turnaround time of a process is defined as:|Completion time - Arrival time|Burst time - Arrival time|Waiting time - Burst time|Completion time - Burst time|a|Turnaround = Completion - Arrival. Waiting = Turnaround - Burst."
"Which OS component gives the CPU to the process chosen by the short-term scheduler?|Loader|Dispatcher|Swapper|Linker|b|The dispatcher does the context switch, switches to user mode and jumps to the process."
)
SCHED_MEDIUM=(
"Which algorithm gives the minimum average waiting time for a set of processes?|FCFS|Round Robin|SJF|Priority|c|SJF is provably optimal for average waiting time when burst times are known."
"The convoy effect is mainly associated with:|FCFS|Round Robin|SRTF|Multilevel queue|a|In FCFS, short processes get stuck behind one long CPU-bound process."
"If the Round Robin time quantum is made very large, RR behaves like:|SJF|FCFS|Priority|SRTF|b|With a huge quantum no process is ever preempted, so RR becomes FCFS."
"Which technique solves starvation in priority scheduling?|Paging|Aging|Thrashing|Spooling|b|Aging slowly raises the priority of processes that have waited a long time."
)
SCHED_HARD=(
"The default Linux scheduler for normal tasks from kernel 2.6.23 until 6.5 was:|O(1) scheduler|CFS|EEVDF|BFS|b|The Completely Fair Scheduler (CFS) was used from 2.6.23 and replaced by EEVDF in Linux 6.6."
"CFS picks the next task from a red-black tree ordered by:|Priority number|Arrival time|Virtual runtime (vruntime)|Remaining burst time|c|CFS runs the task with the smallest vruntime (the leftmost node of the tree)."
"Which Linux scheduling policy is a REAL-TIME policy?|SCHED_OTHER|SCHED_BATCH|SCHED_IDLE|SCHED_FIFO|d|SCHED_FIFO and SCHED_RR are real-time policies; SCHED_OTHER is normal time-sharing."
"A very SMALL time quantum in Round Robin mainly causes:|Starvation|High context-switch overhead|Convoy effect|Deadlock|b|Every quantum ends with a context switch, so a tiny quantum wastes CPU time on switching."
)
PROC_EASY=(
"Which system call creates a new process in Linux?|exec()|fork()|wait()|exit()|b|fork() creates a child process that is a copy of the parent."
"What does fork() return in the CHILD process?|The child's PID|The parent's PID|0|-1|c|fork() returns 0 in the child, the child's PID in the parent, and -1 on failure."
"Threads of the same process SHARE which of these?|Stack|Registers|Program counter|Heap and global data|d|Threads share code, heap, globals and open files; each thread has its own stack, registers and PC."
"Which command lists running processes in Linux?|ls|ps|cd|chmod|b|ps lists processes; 'ps -eLf' also shows threads (LWP column)."
)
PROC_MEDIUM=(
"A process that has terminated but whose parent has not called wait() yet is a:|Orphan process|Zombie process|Daemon|Idle process|b|A zombie keeps its process-table entry until the parent reads its exit status with wait()."
"If a parent dies before its child, the orphan child is adopted by:|The shell|init/systemd (PID 1) or a subreaper|The scheduler|Its sibling|b|Orphans are re-parented to PID 1 (or a subreaper), which reaps them when they exit."
"Which call replaces the current process image with a new program?|fork()|exec()|clone()|wait()|b|The exec() family loads a new program into the same process; the PID does not change."
"In the many-to-one threading model, if one thread makes a blocking system call:|Only that thread blocks|The whole process blocks|A new kernel thread is created|Nothing happens|b|All user threads map to one kernel thread, so one blocking call blocks them all."
)
PROC_HARD=(
"In Linux, both fork() and pthread_create() are built on which system call?|exec()|clone()|vfork()|spawn()|b|clone() with different flags (CLONE_VM, CLONE_FILES, ...) creates either a process or a thread."
"Copy-on-write (COW) during fork() means:|All memory is copied immediately|Pages are shared until one process writes to them|The child cannot write memory|Only the stack is copied|b|Parent and child share pages read-only; a page is copied only when someone writes to it."
"Where can you see the threads of process 1234 in Linux?|/proc/1234/task/|/proc/1234/fd/|/etc/threads|/dev/1234|a|Each thread has a directory /proc/PID/task/TID."
"Linux with NPTL uses which threading model?|Many-to-one|One-to-one|Many-to-many|Two-level|b|NPTL maps every user thread to its own kernel task (one-to-one)."
)
IPC_EASY=(
"The pipe() system call creates a:|Named pipe|Anonymous (ordinary) pipe|Socket|Message queue|b|pipe() creates an anonymous one-way pipe, normally used between related processes."
"In the command 'ls | wc -l' the '|' symbol creates a:|Signal|Pipe|Semaphore|Shared memory segment|b|The shell connects the stdout of ls to the stdin of wc through a pipe."
"Which command creates a named pipe (FIFO) in Linux?|mkdir|mkfifo|touch|pipe|b|mkfifo creates a FIFO file that unrelated processes can open by name."
"The two basic models of IPC are:|Paging and segmentation|Shared memory and message passing|Fork and exec|Mutex and semaphore|b|Processes either share a memory region or exchange messages through the kernel."
)
IPC_MEDIUM=(
"Which IPC method is usually FASTEST once it is set up?|Message queues|Pipes|Shared memory|Sockets|c|After setup, shared memory needs no system call per transfer; data is accessed directly."
"Which signal can NOT be caught or ignored?|SIGINT|SIGTERM|SIGKILL|SIGUSR1|c|SIGKILL (9) and SIGSTOP cannot be caught, blocked or ignored."
"A process writes to a pipe whose read end is closed by all readers. What happens?|Data is stored forever|It receives SIGPIPE|It becomes a zombie|The pipe grows|b|The writer gets SIGPIPE (write() fails with EPIPE if the signal is ignored)."
"Which command lists System V IPC objects (shared memory, semaphores, queues)?|ipcs|lsof|top|df|a|ipcs shows System V IPC objects; ipcrm removes them."
)
IPC_HARD=(
"The default pipe capacity on modern Linux is:|512 bytes|4 KiB|64 KiB|1 MiB|c|Since Linux 2.6.11 the default is 65536 bytes; it can be changed with fcntl(F_SETPIPE_SZ)."
"Writes of up to PIPE_BUF bytes to a pipe are guaranteed to be:|Atomic|Encrypted|Stored forever|Non-blocking|a|POSIX guarantees writes of at most PIPE_BUF (4096 bytes on Linux) are not mixed with other writers."
"Shared memory needs extra care mainly because:|It is very slow|The kernel copies every write|Processes must synchronize access themselves|It only works over networks|c|The kernel does not coordinate access, so processes need semaphores or mutexes to avoid races."
"Which POSIX call creates or opens a shared memory object?|shmget()|shm_open()|mmap_open()|msgget()|b|shm_open() is the POSIX API (then ftruncate + mmap); shmget() is the older System V API."
)
SYNC_EASY=(
"Code that accesses shared resources is called the:|Entry section|Critical section|Remainder section|Exit section|b|Only one process at a time should execute in its critical section."
"A binary semaphore can take the values:|0 and 1 only|Any integer|Only positive values|-1 and 1|a|A binary semaphore (like a mutex lock) is either 0 or 1."
"Deadlock is a situation where:|A process runs forever|Processes wait for each other forever|The CPU is idle|Memory is full|b|Each process holds a resource and waits for one held by another process in the set."
"The wait() / P() operation on a semaphore:|Increments it|Decrements it|Resets it to 0|Deletes it|b|wait() decrements the value (blocking if none is available); signal() increments it."
)
SYNC_MEDIUM=(
"Which is NOT one of the four necessary conditions for deadlock?|Mutual exclusion|Hold and wait|Preemption|Circular wait|c|The conditions are mutual exclusion, hold and wait, NO preemption, and circular wait."
"When the result depends on the order in which threads access shared data, it is a:|Deadlock|Race condition|Starvation|Livelock|b|A race condition happens when unsynchronized accesses interleave unpredictably."
"The Banker's algorithm is used for deadlock:|Prevention|Avoidance|Detection|Recovery|b|It only grants requests that keep the system in a safe state, so it avoids deadlock."
"A critical-section solution must satisfy mutual exclusion, progress and:|Bounded waiting|Preemption|Aging|Paging|a|Bounded waiting limits how often others can enter before a waiting process gets its turn."
)
SYNC_HARD=(
"Peterson's solution works for how many processes?|1|2|Any number|Only threads|b|Peterson's algorithm is a classic two-process solution using flag[] and turn."
"Dining philosophers (5 seats): allowing at most 4 philosophers at the table at once:|Causes deadlock|Prevents deadlock|Starves everyone|Has no effect|b|With at most 4 seated, at least one philosopher can always get both chopsticks, so circular wait is impossible."
"Processes keep changing state in response to each other but make no progress. This is:|Deadlock|Livelock|Race condition|Thrashing|b|In livelock the processes are not blocked, but they keep reacting to each other without progress."
"Bounded buffer with semaphores empty, full, mutex: 'empty' starts at:|0|1|Buffer size N|-1|c|empty counts free slots (N), full counts filled slots (0), mutex starts at 1."
)

# helper functions
rand()    { echo $(( RANDOM % ($2 - $1 + 1) + $1 )); }
fmt_div() { awk -v a="$1" -v b="$2" 'BEGIN{printf "%.2f", a/b}'; }
num_equal() {
    awk -v a="$1" -v b="$2" 'BEGIN{d=a-b; if(d<0)d=-d; exit !(d<=0.015)}'
}
pause()   { read -rp "  Press Enter to continue..." _ || true; }
clear_screen() { [[ -t 1 ]] && clear; }
line()    { echo "${CYAN}------------------------------------------------------------${RESET}"; }

ask_choice() {
    local prompt=$1 lo=$2 hi=$3 def=${4:-} v
    while true; do
        read -rp "$prompt" v || return 1
        [[ -z $v && -n $def ]] && v=$def
        if [[ $v =~ ^[0-9]+$ ]]; then
            v=$((10#$v))
            if (( v >= lo && v <= hi )); then echo "$v"; return 0; fi
        fi
        echo "  ${RED}Please enter a number from $lo to $hi.${RESET}" >&2
    done
}

# title banner
banner() {
    echo "${BOLD}${BLUE}"
    echo "  ============================================================"
    echo "        OS CONCEPTS INTERACTIVE TUTORIAL GENERATOR"
    echo "     Scheduling | Processes & Threads | IPC | Synchronization"
    echo "  ============================================================${RESET}"
}

# pick a question from the bank
load_mcq() {
    local key=$1 lvl=$2 i o1 o2 o3 o4
    local -n bank="${key}_${LEVELS[lvl]}"
    local -a avail=()
    for i in "${!bank[@]}"; do
        [[ -z ${USED["$key$lvl:$i"]+x} ]] && avail+=("$i")
    done
    (( ${#avail[@]} == 0 )) && return 1
    i=${avail[RANDOM % ${#avail[@]}]}
    USED["$key$lvl:$i"]=1
    IFS='|' read -r Q_TEXT o1 o2 o3 o4 Q_ANS Q_EXPLAIN <<< "${bank[i]}"
    Q_OPTS=("$o1" "$o2" "$o3" "$o4")
    Q_TYPE="mcq"
}

# cpu scheduling exercises
gen_SCHED() {
    local lvl=$1 n q=0 i t=0 sum=0 run finished=0 algo table gantt="" wts=""
    local -a b=() wt=() rem=() ct=() order=()
    case $lvl in
        0) n=3; algo="FCFS" ;;
        1) n=4; algo="SJF (non-preemptive)" ;;
        2) n=4; q=$(rand 2 4); algo="Round Robin (time quantum = $q)" ;;
    esac
    for ((i=0; i<n; i++)); do b[i]=$(rand 1 10); done
    table=$(printf '    %-8s %s\n' "Process" "Burst"
            for ((i=0; i<n; i++)); do printf '    %-8s %s\n' "P$((i+1))" "${b[i]}"; done)

    if (( lvl == 0 )); then
        order=($(seq 0 $((n-1))))
    elif (( lvl == 1 )); then
        order=($(for ((i=0; i<n; i++)); do echo "${b[i]} $i"; done | sort -n -k1,1 -k2,2 | awk '{print $2}'))
    fi

    if (( lvl < 2 )); then
        for i in "${order[@]}"; do
            wt[i]=$t
            gantt+="P$((i+1))[$t-$((t+b[i]))] "
            (( t += b[i] ))
        done
    else
        rem=("${b[@]}")
        while (( finished < n )); do
            for ((i=0; i<n; i++)); do
                (( rem[i] > 0 )) || continue
                run=$(( rem[i] < q ? rem[i] : q ))
                gantt+="P$((i+1))[$t-$((t+run))] "
                (( t += run, rem[i] -= run ))
                if (( rem[i] == 0 )); then ct[i]=$t; (( finished++ )); fi
            done
        done
        for ((i=0; i<n; i++)); do wt[i]=$(( ct[i] - b[i] )); done
    fi
    for ((i=0; i<n; i++)); do (( sum += wt[i] )); wts+="P$((i+1))=${wt[i]}  "; done

    Q_TYPE="num"
    Q_ANS=$(fmt_div "$sum" "$n")
    Q_TEXT="All processes arrive at time 0 (in order P1..P$n) and are scheduled with ${algo}.\n${table}\nWhat is the AVERAGE WAITING TIME? (round to 2 decimals)"
    Q_EXPLAIN="Gantt chart  : ${gantt}\nWaiting times: ${wts}\nAverage      = ${sum} / ${n} = ${Q_ANS}"
}

# process and thread exercises
gen_PROC() {
    local lvl=$1 n k m p c i code="" s f
    Q_TYPE="num"
    case $lvl in
        0)  n=$(rand 1 4)
            for ((i=0; i<n; i++)); do code+="        fork();\n"; done
            Q_TEXT="How many times is \"Hello\" printed by this C program?\n\n    int main() {\n${code}        puts(\"Hello\");\n        return 0;\n    }"
            Q_ANS=$(( 1 << n ))
            Q_EXPLAIN="Each fork() doubles the number of processes. After $n fork() call(s) there are 2^$n = $Q_ANS processes, and each prints once." ;;
        1)  if (( RANDOM % 2 )); then
                n=$(rand 2 5)
                Q_TEXT="A program calls fork() $n times in a row (no if/else around them).\nHow many CHILD processes are created (not counting the original process)?"
                Q_ANS=$(( (1 << n) - 1 ))
                Q_EXPLAIN="Total processes = 2^$n = $((1 << n)). Excluding the original: $((1 << n)) - 1 = $Q_ANS."
            else
                k=$(rand 2 5); m=$(rand 2 4)
                Q_TEXT="The main thread creates $k threads. Each of those $k threads creates $m more threads.\nHow many threads exist in total, including the main thread? (none have exited)"
                Q_ANS=$(( 1 + k + k*m ))
                Q_EXPLAIN="1 (main) + $k + ($k x $m = $((k*m))) = $Q_ANS threads."
            fi ;;
        2)  if (( RANDOM % 2 )); then
                n=$(rand 2 4)
                Q_TEXT="How many times is \"Hi\" printed? (output goes to the terminal)\n\n    int main() {\n        for (int i = 0; i < $n; i++) {\n            fork();\n            puts(\"Hi\");\n        }\n        return 0;\n    }"
                Q_ANS=$(( (1 << (n+1)) - 2 ))
                Q_EXPLAIN="In iteration i the processes double to 2^(i+1), and each prints once.\nTotal = 2^1 + 2^2 + ... + 2^$n = 2^$((n+1)) - 2 = $Q_ANS."
            else
                p=$(( $(rand 10 19) * 5 )); c=$(( 1 << $(rand 1 4) ))
                Q_TEXT="By Amdahl's law, a program that is ${p}% parallelizable runs on $c cores.\nWhat is the maximum SPEEDUP? (round to 2 decimals)"
                Q_ANS=$(awk -v p="$p" -v n="$c" 'BEGIN{f=p/100; printf "%.2f", 1/((1-f)+f/n)}')
                s=$(awk -v p="$p" 'BEGIN{printf "%.2f", 1-p/100}')
                f=$(awk -v p="$p" -v n="$c" 'BEGIN{printf "%.4f", p/100/n}')
                Q_EXPLAIN="Speedup = 1 / ((1 - P) + P/N) = 1 / ($s + $f) = $Q_ANS"
            fi ;;
    esac
}

# ipc exercises
gen_IPC() {
    local lvl=$1 n d r w k m c p x
    Q_TYPE="num"
    case $lvl in
        0)  n=$(rand 3 6)
            Q_TEXT="$n processes must each talk to every other process in BOTH directions using\nordinary pipes (each pipe is one-way). What is the minimum number of pipes needed?"
            Q_ANS=$(( n*(n-1) ))
            Q_EXPLAIN="Pairs = n(n-1)/2 = $((n*(n-1)/2)). Each pair needs 2 one-way pipes, so total = n(n-1) = $Q_ANS." ;;
        1)  d=$(( 1 << $(rand 0 4) )); r=$(rand 1 20); w=$(( r + d ))
            Q_TEXT="A Linux pipe has the default capacity of 64 KiB and starts empty.\nA writer pushes $w KiB/s into it while a reader removes $r KiB/s.\nAfter how many seconds does the writer first BLOCK?"
            Q_ANS=$(( 64 / d ))
            Q_EXPLAIN="Net fill rate = $w - $r = $d KiB/s. Time to fill = 64 / $d = $Q_ANS s.\nA write() to a full pipe blocks until the reader frees space." ;;
        2)  d=$(rand 1 5); x=$(rand 2 8); k=$(rand 0 10); m=$(( k + d*x )); c=$(rand 1 5); p=$(( c + d ))
            Q_TEXT="A message queue holds at most $m messages and currently contains $k.\nA producer sends $p messages/s and a consumer receives $c messages/s.\nAfter how many seconds does msgsnd() start to BLOCK because the queue is full?"
            Q_ANS=$x
            Q_EXPLAIN="Free slots = $m - $k = $((m-k)). Net growth = $p - $c = $d msg/s. Time = $((m-k)) / $d = $x s." ;;
    esac
}

# synchronization exercises
gen_SYNC() {
    local lvl=$1 s a b n m i work avail seq="" steps="" progress=1 all=1 table
    local -a mx=() al=() nd=() fin=()
    case $lvl in
        0)  Q_TYPE="num"; s=$(rand 0 5); a=$(rand 2 8); b=$(rand 1 6)
            Q_TEXT="A counting semaphore S is initialised to $s. Processes then perform $a wait(S)\nand $b signal(S) operations. What is the final value of S?\n(Textbook definition: a negative value = number of blocked processes.)"
            Q_ANS=$(( s - a + b ))
            Q_EXPLAIN="Each wait() subtracts 1 and each signal() adds 1: $s - $a + $b = $Q_ANS."
            (( Q_ANS < 0 )) && Q_EXPLAIN+=" So $(( -Q_ANS )) process(es) are still blocked." ;;
        1)  Q_TYPE="num"; n=$(rand 2 6); m=$(rand 2 6)
            Q_TEXT="$n processes share one resource type. Each process may need up to $m instances.\nWhat is the MINIMUM number of instances that guarantees deadlock can never occur?"
            Q_ANS=$(( n*(m-1) + 1 ))
            Q_EXPLAIN="Worst case: every process holds $((m-1)) and waits for 1 more = $n x $((m-1)) = $((n*(m-1))).\nOne extra instance lets one process finish and release: $Q_ANS." ;;
        2)  Q_TYPE="yn"; n=4
            for ((i=0; i<n; i++)); do
                mx[i]=$(rand 3 9); al[i]=$(rand 0 $(( mx[i]-1 ))); nd[i]=$(( mx[i]-al[i] )); fin[i]=0
            done
            avail=$(rand 0 3); work=$avail
            table=$(printf '    %-8s %-11s %-5s %s\n' "Process" "Allocation" "Max" "Need"
                    for ((i=0; i<n; i++)); do printf '    %-8s %-11s %-5s %s\n' "P$((i+1))" "${al[i]}" "${mx[i]}" "?"; done)
            while (( progress )); do
                progress=0
                for ((i=0; i<n; i++)); do
                    if (( !fin[i] && nd[i] <= work )); then
                        steps+="  P$((i+1)): Need ${nd[i]} <= Work $work -> finishes, releases ${al[i]} -> Work = $(( work + al[i] ))\n"
                        (( work += al[i] )); fin[i]=1; seq+="P$((i+1)) "; progress=1
                    fi
                done
            done
            for ((i=0; i<n; i++)); do (( fin[i] )) || all=0; done
            Q_TEXT="Banker's algorithm with ONE resource type. Available = $avail\n${table}\nIs the system in a SAFE state?"
            Q_EXPLAIN="Need = Max - Allocation = (${nd[*]}). Start with Work = $avail.\n${steps}"
            if (( all )); then
                Q_ANS="y"; Q_EXPLAIN+="All processes can finish, so it is SAFE. Safe sequence: $seq"
            else
                Q_ANS="n"; Q_EXPLAIN+="No remaining process has Need <= Work ($work), so it is UNSAFE (deadlock possible)."
            fi ;;
    esac
}

# ask a question and check the answer
ask_question() {
    local qn=$1 total=$2 t=$3 lvl=$4 ans prompt re ok=1 letters=(a b c d) i
    echo
    line
    echo "${BOLD}Question $qn of $total${RESET}  ${YELLOW}[${TOPICS[t]} | ${LEVELS[lvl]} | ${POINTS_FOR[lvl]} pt]${RESET}"
    line
    printf '%b\n' "$Q_TEXT"
    case $Q_TYPE in
        mcq) for i in 0 1 2 3; do echo "    ${letters[i]}) ${Q_OPTS[i]}"; done
             prompt="  Your answer (a-d, q to quit): "; re='^[a-dA-D]$' ;;
        yn)  prompt="  Your answer (y/n, q to quit): "; re='^[yYnN]$' ;;
        num) prompt="  Your answer (number, q to quit): "; re='^-?[0-9]+([.][0-9]+)?$' ;;
    esac
    while true; do
        read -rp "$prompt" ans || return 2
        ans=${ans// /}
        [[ ${ans,,} == q ]] && return 2
        [[ $ans =~ $re ]] && break
        echo "  ${RED}Invalid input, try again.${RESET}"
    done

    if [[ $Q_TYPE == num ]]; then
        num_equal "$ans" "$Q_ANS" && ok=0
    else
        [[ ${ans,,} == "$Q_ANS" ]] && ok=0
    fi

    if (( ok == 0 )); then
        echo "  ${GREEN}${BOLD}Correct! +${POINTS_FOR[lvl]}${RESET}"
    else
        echo "  ${RED}${BOLD}Wrong.${RESET} Correct answer: ${BOLD}${Q_ANS}${RESET}"
    fi
    printf '  %bExplanation:%b\n' "$CYAN" "$RESET"
    printf '%b\n' "$Q_EXPLAIN" | sed 's/^/    /'
    return $ok
}

# quiz loop
run_quiz() {
    local topic=$1 lvl=$2 count=$3 qn t rc
    USED=(); R_TOPIC=(); R_TYPE=(); R_RESULT=(); R_POINTS=()
    for ((qn=1; qn<=count; qn++)); do
        if (( topic == 4 )); then t=$(( RANDOM % 4 )); else t=$topic; fi
        if (( RANDOM % 2 )) || ! load_mcq "${TOPIC_KEYS[t]}" "$lvl"; then
            "gen_${TOPIC_KEYS[t]}" "$lvl"
        fi
        ask_question "$qn" "$count" "$t" "$lvl"; rc=$?
        if (( rc == 2 )); then echo; echo "  ${YELLOW}Quiz stopped early.${RESET}"; break; fi
        R_TOPIC+=("$t"); R_TYPE+=("$Q_TYPE")
        if (( rc == 0 )); then R_RESULT+=(1); R_POINTS+=("${POINTS_FOR[lvl]}")
        else                   R_RESULT+=(0); R_POINTS+=(0); fi
    done
    if (( ${#R_RESULT[@]} > 0 )); then show_report "$topic" "$lvl"
    else echo "  No questions answered, nothing recorded."; fi
    pause
}

# quiz report
show_report() {
    local topic=$1 lvl=$2 i n=${#R_RESULT[@]} correct=0 score=0 max=0 pct grade tname type res
    local -a tt=(0 0 0 0) tc=(0 0 0 0)
    echo
    echo "${BOLD}${BLUE}  ====================== QUIZ REPORT ======================${RESET}"
    printf '  %-3s %-29s %-10s %-7s %s\n' "#" "Topic" "Type" "Points" "Result"
    for ((i=0; i<n; i++)); do
        (( max += POINTS_FOR[lvl], score += R_POINTS[i], correct += R_RESULT[i] ))
        (( tt[R_TOPIC[i]]++, tc[R_TOPIC[i]] += R_RESULT[i] ))
        case ${R_TYPE[i]} in mcq) type="MCQ";; num) type="Numerical";; yn) type="Yes/No";; esac
        if (( R_RESULT[i] )); then res="${GREEN}Correct${RESET}"; else res="${RED}Wrong${RESET}"; fi
        printf '  %-3s %-29s %-10s %-7s %s\n' "$((i+1))" "${TOPICS[R_TOPIC[i]]}" "$type" "${R_POINTS[i]}/${POINTS_FOR[lvl]}" "$res"
    done
    pct=$(( score * 100 / max ))
    if   (( pct >= 90 )); then grade="A+"
    elif (( pct >= 80 )); then grade="A"
    elif (( pct >= 70 )); then grade="B"
    elif (( pct >= 60 )); then grade="C"
    elif (( pct >= 50 )); then grade="D"
    else grade="F"; fi
    echo
    echo "  Correct answers : $correct / $n"
    echo "  Score           : ${BOLD}$score / $max  ($pct%)   Grade: $grade${RESET}"

    echo
    echo "  ${BOLD}Feedback:${RESET}"
    for i in 0 1 2 3; do
        (( tt[i] == 0 )) && continue
        if (( tc[i] * 100 / tt[i] < 60 )); then
            echo "   - ${YELLOW}Revise ${TOPICS[i]} ($((tc[i]))/$((tt[i])) correct). See Study Notes in the main menu.${RESET}"
        else
            echo "   - ${GREEN}Good work on ${TOPICS[i]} ($((tc[i]))/$((tt[i])) correct).${RESET}"
        fi
    done
    if   (( pct >= 80 && lvl < 2 )); then echo "   - Excellent! Try the ${LEVELS[lvl+1]} level next."
    elif (( pct >= 80 ));            then echo "   - Outstanding! You have mastered the HARD level."
    elif (( pct < 50 && lvl > 0 ));  then echo "   - Try the ${LEVELS[lvl-1]} level first to build up the basics."
    else                                  echo "   - Keep practising: every quiz generates new numbers."
    fi

    if (( topic == 4 )); then tname="Mixed"; else tname=${TOPICS[topic]}; fi
    echo "$(date '+%Y-%m-%d %H:%M'),$STUDENT,$tname,${LEVELS[lvl]},$score,$max,$pct" >> "$SCORE_FILE"
    echo
    echo "  Result saved to $(basename "$SCORE_FILE")"
}

# menus
quiz_setup() {
    local topic lvl count i
    echo
    echo "${BOLD}Select a topic:${RESET}"
    for i in "${!TOPICS[@]}"; do echo "  $((i+1))) ${TOPICS[i]}"; done
    echo "  5) Mixed (all topics)"
    topic=$(ask_choice "  Topic [1-5]: " 1 5) || return
    echo
    echo "${BOLD}Select difficulty:${RESET}"
    echo "  1) Easy   (1 point each)"
    echo "  2) Medium (2 points each)"
    echo "  3) Hard   (3 points each)"
    lvl=$(ask_choice "  Difficulty [1-3]: " 1 3) || return
    count=$(ask_choice "  Number of questions [1-20, default 5]: " 1 20 5) || return
    run_quiz $((topic-1)) $((lvl-1)) "$count"
}

# study notes
show_notes() {
    local t
    echo
    echo "${BOLD}Study notes - choose a topic:${RESET}"
    for t in "${!TOPICS[@]}"; do echo "  $((t+1))) ${TOPICS[t]}"; done
    t=$(ask_choice "  Topic [1-4]: " 1 4) || return
    echo
    line
    case $t in
    1) cat <<'EOF'
  CPU SCHEDULING
  - Turnaround time = Completion - Arrival
  - Waiting time    = Turnaround - Burst
  - FCFS : run in arrival order (non-preemptive). Problem: convoy effect.
  - SJF  : shortest burst first. Optimal average waiting time.
  - SRTF : preemptive SJF (shortest remaining time first).
  - RR   : each process gets a time quantum q, then goes to the back
           of the queue. Large q -> FCFS, tiny q -> many context switches.
  - Priority: highest priority first. Starvation fixed by AGING.
  - Linux: CFS (vruntime, red-black tree), EEVDF since 6.6;
           real-time policies SCHED_FIFO and SCHED_RR.
EOF
    ;;
    2) cat <<'EOF'
  PROCESSES & THREADS
  - fork() creates a child: returns 0 in child, child PID in parent.
  - n fork() calls in a row -> 2^n processes (2^n - 1 children).
  - exec() replaces the program; wait() collects a child's exit status.
  - Zombie: finished, but parent has not called wait().
  - Orphan: parent died first; adopted by init/systemd (PID 1).
  - Threads share code, heap, globals, files; each has its own
    stack, registers and program counter.
  - Models: many-to-one, one-to-one (Linux NPTL), many-to-many.
  - Amdahl's law: Speedup = 1 / ((1 - P) + P / N)
  - Try it: ps -eLf   |   ls /proc/$$/task
EOF
    ;;
    3) cat <<'EOF'
  INTER-PROCESS COMMUNICATION
  - Two models: shared memory (fast) and message passing (kernel copies).
  - Ordinary pipe: pipe(), one-way, related processes. Shell: ls | wc -l
  - Named pipe (FIFO): mkfifo, unrelated processes can use it.
  - Linux pipe capacity: 64 KiB by default; writer blocks when full.
  - Writes <= PIPE_BUF (4096 bytes) are atomic.
  - Writing to a pipe with no readers -> SIGPIPE.
  - Message queues: msgsnd()/msgrcv() (System V) or mq_open (POSIX).
  - Shared memory: shmget()/shm_open() + mmap; needs synchronization.
  - Signals: SIGKILL and SIGSTOP cannot be caught.
  - Try it: ipcs   |   mkfifo /tmp/f; cat /tmp/f & echo hi > /tmp/f
EOF
    ;;
    4) cat <<'EOF'
  SYNCHRONIZATION & DEADLOCK
  - Critical section requirements: mutual exclusion, progress,
    bounded waiting.
  - Semaphore: wait()/P() decrements, signal()/V() increments.
    Binary semaphore = 0/1. Counting semaphore = any value.
  - Bounded buffer: empty = N, full = 0, mutex = 1.
  - Peterson's solution: 2 processes (flag[] and turn).
  - Deadlock conditions: mutual exclusion, hold and wait,
    no preemption, circular wait (all four needed).
  - Deadlock-free guarantee: resources >= n(m - 1) + 1
  - Banker's algorithm (avoidance): Need = Max - Allocation;
    repeatedly run any process with Need <= Work, then
    Work += its Allocation. All finish -> SAFE.
EOF
    ;;
    esac
    line
    pause
}

# score history
show_history() {
    echo
    if [[ ! -s $SCORE_FILE ]]; then
        echo "  No scores recorded yet. Take a quiz first!"; pause; return
    fi
    echo "${BOLD}  Last 10 attempts:${RESET}"
    printf '  %-17s %-12s %-28s %-7s %-7s %s\n' "Date" "Student" "Topic" "Level" "Score" "%"
    tail -n 10 "$SCORE_FILE" | awk -F, '{printf "  %-17s %-12s %-28s %-7s %-7s %s%%\n", $1, $2, $3, $4, $5"/"$6, $7}'
    awk -F, -v me="$STUDENT" '
        { n++; s += $7; if ($7 > b) b = $7
          if ($2 == me) { mn++; ms += $7; if ($7 > mb) mb = $7 } }
        END {
          printf "\n  All students : %d attempts, average %.1f%%, best %d%%\n", n, s/n, b
          if (mn) printf "  You (%s)    : %d attempts, average %.1f%%, best %d%%\n", me, mn, ms/mn, mb
          else    printf "  You (%s)    : no attempts yet\n", me
        }' "$SCORE_FILE"
    pause
}

# help
show_help() {
    echo
    line
    cat <<'EOF'
  HOW IT WORKS
  1. Choose a topic (or Mixed) and a difficulty level.
  2. Each question is either:
       - an MCQ from the built-in question bank, or
       - a GENERATED exercise with random numbers (scheduling,
         fork counting, pipes, semaphores, Banker's algorithm...),
         so every quiz is different.
  3. Your answer is checked instantly, with an explanation.
  4. Points: Easy = 1, Medium = 2, Hard = 3 per question.
  5. At the end you get a report, a grade, feedback per topic,
     and the result is saved to scores.csv.

  Tips: type q during a quiz to stop early.
        Numerical answers: round to 2 decimal places.
EOF
    line
    pause
}

# main program
main() {
    if (( BASH_VERSINFO[0] < 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 3) )); then
        echo "This program needs Bash 4.3 or newer." >&2; exit 1
    fi
    if [[ ${1:-} == "-h" || ${1:-} == "--help" ]]; then
        echo "Usage: $0    (interactive OS concepts tutor)"; exit 0
    fi
    trap 'echo; echo "${YELLOW}Interrupted. Goodbye!${RESET}"; exit 130' INT

    clear_screen
    banner
    read -rp "  Enter your name: " STUDENT || exit 0
    STUDENT=${STUDENT:-${USER:-student}}
    STUDENT=${STUDENT//,/ }

    local ch
    while true; do
        clear_screen
        banner
        echo "  Welcome, ${BOLD}$STUDENT${RESET}!"
        echo
        echo "  1) Start practice quiz"
        echo "  2) Study notes (quick revision)"
        echo "  3) View score history"
        echo "  4) Help / How it works"
        echo "  5) Exit"
        echo
        read -rp "  Choose an option [1-5]: " ch || exit 0
        case $ch in
            1) quiz_setup ;;
            2) show_notes ;;
            3) show_history ;;
            4) show_help ;;
            5) echo "  Goodbye, $STUDENT! Keep learning."; exit 0 ;;
            *) echo "  ${RED}Invalid option.${RESET}"; sleep 1 ;;
        esac
    done
}

main "$@"
