      *> Roman Century communications project - benchmark analysis (COBOL).
      *> GnuCOBOL equivalent of scripts/analyze_bench.py.  Reads, from the
      *> repository root:
      *>   data/creation_log.jsonl        10-bot pilot creation/dispatch events
      *>   data/replies.jsonl             10-bot pilot replies
      *>   data/profile_timestamps.json   store.db mtimes for all 100 bots
      *>   roster/century_roster.json     roster with roles
      *> Build:  cobc -x -free -o analyze_bench scripts/analyze_bench.cob
      *> Run:    ./analyze_bench          (from the repository root)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANALYZE-BENCH.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CRE-FILE ASSIGN TO "data/creation_log.jsonl"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS WS-FS.
           SELECT REP-FILE ASSIGN TO "data/replies.jsonl"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS WS-FS.
           SELECT PRO-FILE ASSIGN TO "data/profile_timestamps.json"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS WS-FS.
           SELECT ROS-FILE ASSIGN TO "roster/century_roster.json"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS WS-FS.

       DATA DIVISION.
       FILE SECTION.
       FD  CRE-FILE.
       01  CRE-REC                 PIC X(400).
       FD  REP-FILE.
       01  REP-REC                 PIC X(600).
       FD  PRO-FILE.
       01  PRO-REC                 PIC X(400).
       FD  ROS-FILE.
       01  ROS-REC                 PIC X(400).

       WORKING-STORAGE SECTION.
       01  WS-FS                   PIC XX.
       01  WS-EOF                  PIC X.
       01  WS-LINE                 PIC X(600).
       01  WS-VAL                  PIC X(200).
       01  WS-KEY                  PIC X(40).
       01  WS-NUM                  PIC 9(10)V9(7).
       01  WS-INT                  PIC 9(4).
       01  WS-I                    PIC 9(4).
       01  WS-J                    PIC 9(4).
       01  WS-K                    PIC 9(4).
       01  WS-PTR                  PIC 9(4).
       01  WS-CNT                  PIC 9(4).
       01  WS-TMP                  PIC S9(10)V9(7).
       01  WS-TMPI                 PIC 9(4).
       01  WS-TMPID                PIC X(40).
       01  WS-TMPS                 PIC X(200).

       01  WS-N-CREATED            PIC 9(4) VALUE 0.
       01  WS-START                OCCURS 20 TIMES PIC 9(10)V9(7).
       01  WS-DISP                 OCCURS 20 TIMES PIC 9(10)V9(7).
       01  WS-DISP-ID              OCCURS 20 TIMES PIC X(40).

       01  WS-N-REP                PIC 9(4) VALUE 0.
       01  WS-R-N                  OCCURS 20 TIMES PIC 9(4).
       01  WS-R-COMP               OCCURS 20 TIMES PIC 9(6)V9(7).
       01  WS-R-ARR                OCCURS 20 TIMES PIC 9(10)V9(7).
       01  WS-R-SUMM               OCCURS 20 TIMES PIC X(200).

       01  WS-N-PROF               PIC 9(4) VALUE 0.
       01  WS-P-ID                 OCCURS 200 TIMES PIC X(40).
       01  WS-P-NAME               OCCURS 200 TIMES PIC X(80).
       01  WS-P-TS                 OCCURS 200 TIMES PIC 9(10)V9(7).
       01  WS-CUR-ID               PIC X(40).
       01  WS-CUR-NAME             PIC X(80).

       01  WS-N-ROSTER             PIC 9(4) VALUE 0.
       01  WS-RO-ID                OCCURS 200 TIMES PIC X(40).
       01  WS-RO-NAME              OCCURS 200 TIMES PIC X(80).
       01  WS-N-ROLE               PIC 9(4) VALUE 0.
       01  WS-ROLE-NAME            OCCURS 20 TIMES PIC X(30).
       01  WS-ROLE-CNT             OCCURS 20 TIMES PIC 9(4).
       01  WS-ROLE-ORDER           PIC X(30).
       01  WS-ROLE-PAD             PIC X(27).

       01  WS-PILOT-TS             OCCURS 20 TIMES PIC 9(10)V9(7).
       01  WS-GAPS                 OCCURS 20 TIMES PIC 9(6)V9(7).
       01  WS-N-GAPS               PIC 9(4).
       01  WS-LAT                  OCCURS 20 TIMES PIC 9(6)V9(7).
       01  WS-COMP                 OCCURS 20 TIMES PIC 9(6)V9(7).
       01  WS-LAST-ARR             PIC 9(10)V9(7) VALUE 0.

       01  WS-NEW-MIN              PIC 9(10)V9(7) VALUE 9999999999.
       01  WS-NEW-MAX              PIC 9(10)V9(7) VALUE 0.
       01  WS-N-NEW                PIC 9(4) VALUE 0.
       01  WS-WAVE-MIN             PIC 9(10)V9(7) VALUE 9999999999.
       01  WS-WAVE-MAX             PIC 9(10)V9(7) VALUE 0.
       01  WS-N-WAVE               PIC 9(4) VALUE 0.
       01  WS-IS-PILOT             PIC X.
       01  WS-PREFIX               PIC X(40).

       01  WS-MED                  PIC 9(6)V9(7).
       01  WS-MINV                 PIC 9(6)V9(7).
       01  WS-MAXV                 PIC 9(6)V9(7).
       01  WS-SPAN                 PIC 9(6)V9(7).
       01  WS-RATE                 PIC 9(6)V9(7).

       01  ED-2                    PIC ZZZ9.99.
       01  ED-1                    PIC ZZZ9.9.
       01  ED-4                    PIC Z9.9999.
       01  ED-I2                   PIC Z9.
       01  ED-I2B                  PIC 99.
       01  ED-I4                   PIC ZZZ9.
       01  WS-OUT                  PIC X(200).
       01  WS-A                    PIC X(12).
       01  WS-B                    PIC X(12).
       01  WS-C                    PIC X(12).

       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM READ-CREATION
           PERFORM READ-REPLIES
           PERFORM READ-PROFILES
           PERFORM READ-ROSTER
           DISPLAY "ROMAN CENTURY COMMS - BENCHMARK ANALYSIS"
           DISPLAY "============================================"
           PERFORM PILOT-CREATION
           PERFORM PILOT-REPLIES
           PERFORM EXPANSION
           PERFORM ROSTER-STATS
           STOP RUN.

      *> ---------- helpers ----------
      *> Extract the value after "KEY": in WS-LINE into WS-VAL.
       GET-VALUE.
           MOVE SPACES TO WS-VAL
           MOVE 0 TO WS-PTR
           INSPECT WS-LINE TALLYING WS-PTR FOR CHARACTERS
               BEFORE INITIAL FUNCTION TRIM(WS-KEY)
           IF WS-PTR < FUNCTION LENGTH(FUNCTION TRIM(WS-LINE))
               ADD FUNCTION LENGTH(FUNCTION TRIM(WS-KEY)) TO WS-PTR
               ADD 1 TO WS-PTR
               MOVE WS-LINE(WS-PTR:) TO WS-VAL
               MOVE FUNCTION TRIM(WS-VAL LEADING) TO WS-VAL
               IF WS-VAL(1:1) = ":"
                   MOVE WS-VAL(2:) TO WS-TMPS
                   MOVE WS-TMPS TO WS-VAL
               END-IF
               MOVE FUNCTION TRIM(WS-VAL LEADING) TO WS-VAL
               IF WS-VAL(1:1) = QUOTE
                   MOVE WS-VAL(2:) TO WS-TMPS
                   MOVE WS-TMPS TO WS-VAL
                   MOVE 0 TO WS-PTR
                   INSPECT WS-VAL TALLYING WS-PTR
                       FOR CHARACTERS BEFORE INITIAL QUOTE
                   IF WS-PTR < FUNCTION LENGTH(WS-VAL)
                       MOVE SPACES TO WS-VAL(WS-PTR + 1:)
                   END-IF
               ELSE
      *>              numeric value: cut at the next comma or brace
                   MOVE 0 TO WS-PTR
                   INSPECT WS-VAL TALLYING WS-PTR
                       FOR CHARACTERS BEFORE INITIAL ","
                   IF WS-PTR < FUNCTION LENGTH(WS-VAL)
                       MOVE SPACES TO WS-VAL(WS-PTR + 1:)
                   END-IF
                   MOVE 0 TO WS-PTR
                   INSPECT WS-VAL TALLYING WS-PTR
                       FOR CHARACTERS BEFORE INITIAL "}"
                   IF WS-PTR < FUNCTION LENGTH(WS-VAL)
                       MOVE SPACES TO WS-VAL(WS-PTR + 1:)
                   END-IF
               END-IF
               MOVE FUNCTION TRIM(WS-VAL) TO WS-VAL
           END-IF.

       HAS-KEY.
           MOVE "N" TO WS-EOF
           IF WS-LINE <> SPACES
               MOVE 0 TO WS-CNT
               INSPECT WS-LINE TALLYING WS-CNT
                   FOR ALL FUNCTION TRIM(WS-KEY)
               IF WS-CNT > 0
                   MOVE "Y" TO WS-EOF
               END-IF
           END-IF.

      *> ---------- input ----------
       READ-CREATION.
           OPEN INPUT CRE-FILE
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ CRE-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CRE-REC TO WS-LINE
                       MOVE '"n"' TO WS-KEY
                       PERFORM GET-VALUE
                       MOVE FUNCTION NUMVAL(WS-VAL) TO WS-INT
                       MOVE '"ts"' TO WS-KEY
                       PERFORM GET-VALUE
                       MOVE FUNCTION NUMVAL(WS-VAL) TO WS-NUM
                       MOVE '"event"' TO WS-KEY
                       PERFORM GET-VALUE
                       IF WS-VAL = "create_start"
                           MOVE WS-NUM TO WS-START(WS-INT)
                       ELSE
                           MOVE WS-NUM TO WS-DISP(WS-INT)
                           MOVE '"id"' TO WS-KEY
                           PERFORM GET-VALUE
                           MOVE WS-VAL TO WS-DISP-ID(WS-INT)
                           ADD 1 TO WS-N-CREATED
                       END-IF
               END-READ
           END-PERFORM
           CLOSE CRE-FILE.

       READ-REPLIES.
           OPEN INPUT REP-FILE
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ REP-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-N-REP
                       MOVE REP-REC TO WS-LINE
                       MOVE '"n"' TO WS-KEY
                       PERFORM GET-VALUE
                       MOVE FUNCTION NUMVAL(WS-VAL) TO WS-R-N(WS-N-REP)
                       MOVE '"compute_s"' TO WS-KEY
                       PERFORM GET-VALUE
                       MOVE FUNCTION NUMVAL(WS-VAL)
                           TO WS-R-COMP(WS-N-REP)
                       MOVE '"arrived_ts"' TO WS-KEY
                       PERFORM GET-VALUE
                       MOVE FUNCTION NUMVAL(WS-VAL)
                           TO WS-R-ARR(WS-N-REP)
                       MOVE '"summary"' TO WS-KEY
                       PERFORM GET-VALUE
                       MOVE WS-VAL TO WS-R-SUMM(WS-N-REP)
               END-READ
           END-PERFORM
           CLOSE REP-FILE.

       READ-PROFILES.
           OPEN INPUT PRO-FILE
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ PRO-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE PRO-REC TO WS-LINE
                       MOVE '"id"' TO WS-KEY
                       PERFORM HAS-KEY
                       IF WS-EOF = "Y"
                           PERFORM GET-VALUE
                           MOVE WS-VAL TO WS-CUR-ID
                       END-IF
                       MOVE '"name"' TO WS-KEY
                       PERFORM HAS-KEY
                       IF WS-EOF = "Y"
                           PERFORM GET-VALUE
                           MOVE WS-VAL TO WS-CUR-NAME
                       END-IF
                       MOVE '"store_db_mtime"' TO WS-KEY
                       PERFORM HAS-KEY
                       IF WS-EOF = "Y"
                           PERFORM GET-VALUE
                           ADD 1 TO WS-N-PROF
                           MOVE WS-CUR-ID TO WS-P-ID(WS-N-PROF)
                           MOVE WS-CUR-NAME TO WS-P-NAME(WS-N-PROF)
                           MOVE FUNCTION NUMVAL(WS-VAL)
                               TO WS-P-TS(WS-N-PROF)
                       END-IF
                       MOVE "N" TO WS-EOF
               END-READ
           END-PERFORM
           CLOSE PRO-FILE.

       READ-ROSTER.
           OPEN INPUT ROS-FILE
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ ROS-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE ROS-REC TO WS-LINE
                       MOVE '"id"' TO WS-KEY
                       PERFORM HAS-KEY
                       IF WS-EOF = "Y"
                           ADD 1 TO WS-N-ROSTER
                           PERFORM GET-VALUE
                           MOVE WS-VAL TO WS-RO-ID(WS-N-ROSTER)
                       END-IF
                       MOVE '"name"' TO WS-KEY
                       PERFORM HAS-KEY
                       IF WS-EOF = "Y"
                           PERFORM GET-VALUE
                           MOVE WS-VAL TO WS-RO-NAME(WS-N-ROSTER)
                       END-IF
                       MOVE '"role"' TO WS-KEY
                       PERFORM HAS-KEY
                       IF WS-EOF = "Y"
                           PERFORM GET-VALUE
                           PERFORM COUNT-ROLE
                       END-IF
                       MOVE "N" TO WS-EOF
               END-READ
           END-PERFORM
           CLOSE ROS-FILE.

       COUNT-ROLE.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N-ROLE
               IF WS-ROLE-NAME(WS-I) = WS-VAL
                   ADD 1 TO WS-ROLE-CNT(WS-I)
                   EXIT PERFORM
               END-IF
           END-PERFORM
           IF WS-I > WS-N-ROLE
               ADD 1 TO WS-N-ROLE
               MOVE WS-VAL TO WS-ROLE-NAME(WS-N-ROLE)
               MOVE 1 TO WS-ROLE-CNT(WS-N-ROLE)
           END-IF.

      *> ---------- sorting (simple exchange sort) ----------
       SORT-GAPS.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I >= WS-N-GAPS
               PERFORM VARYING WS-J FROM 1 BY 1
                   UNTIL WS-J > WS-N-GAPS - WS-I
                   IF WS-GAPS(WS-J) > WS-GAPS(WS-J + 1)
                       MOVE WS-GAPS(WS-J) TO WS-TMP
                       MOVE WS-GAPS(WS-J + 1) TO WS-GAPS(WS-J)
                       MOVE WS-TMP TO WS-GAPS(WS-J + 1)
                   END-IF
               END-PERFORM
           END-PERFORM.

       SORT-LAT.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I >= WS-N-REP
               PERFORM VARYING WS-J FROM 1 BY 1
                   UNTIL WS-J > WS-N-REP - WS-I
                   IF WS-LAT(WS-J) > WS-LAT(WS-J + 1)
                       MOVE WS-LAT(WS-J) TO WS-TMP
                       MOVE WS-LAT(WS-J + 1) TO WS-LAT(WS-J)
                       MOVE WS-TMP TO WS-LAT(WS-J + 1)
                   END-IF
               END-PERFORM
           END-PERFORM.

       SORT-COMP.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I >= WS-N-REP
               PERFORM VARYING WS-J FROM 1 BY 1
                   UNTIL WS-J > WS-N-REP - WS-I
                   IF WS-COMP(WS-J) > WS-COMP(WS-J + 1)
                       MOVE WS-COMP(WS-J) TO WS-TMP
                       MOVE WS-COMP(WS-J + 1) TO WS-COMP(WS-J)
                       MOVE WS-TMP TO WS-COMP(WS-J + 1)
                   END-IF
               END-PERFORM
           END-PERFORM.

       SORT-REPLIES-BY-N.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I >= WS-N-REP
               PERFORM VARYING WS-J FROM 1 BY 1
                   UNTIL WS-J > WS-N-REP - WS-I
                   IF WS-R-N(WS-J) > WS-R-N(WS-J + 1)
                       MOVE WS-R-N(WS-J) TO WS-TMPI
                       MOVE WS-R-N(WS-J + 1) TO WS-R-N(WS-J)
                       MOVE WS-TMPI TO WS-R-N(WS-J + 1)
                       MOVE WS-R-COMP(WS-J) TO WS-TMP
                       MOVE WS-R-COMP(WS-J + 1) TO WS-R-COMP(WS-J)
                       MOVE WS-TMP TO WS-R-COMP(WS-J + 1)
                       MOVE WS-R-ARR(WS-J) TO WS-TMP
                       MOVE WS-R-ARR(WS-J + 1) TO WS-R-ARR(WS-J)
                       MOVE WS-TMP TO WS-R-ARR(WS-J + 1)
                       MOVE WS-R-SUMM(WS-J) TO WS-TMPS
                       MOVE WS-R-SUMM(WS-J + 1) TO WS-R-SUMM(WS-J)
                       MOVE WS-TMPS TO WS-R-SUMM(WS-J + 1)
                   END-IF
               END-PERFORM
           END-PERFORM.

      *> median of WS-N-GAPS sorted gaps -> WS-MED (caller sets table)
       MEDIAN-GAPS.
           IF FUNCTION MOD(WS-N-GAPS, 2) = 1
               COMPUTE WS-K = (WS-N-GAPS + 1) / 2
               MOVE WS-GAPS(WS-K) TO WS-MED
           ELSE
               COMPUTE WS-K = WS-N-GAPS / 2
               COMPUTE WS-MED = (WS-GAPS(WS-K) + WS-GAPS(WS-K + 1)) / 2
           END-IF.

       MEDIAN-LAT.
           IF FUNCTION MOD(WS-N-REP, 2) = 1
               COMPUTE WS-K = (WS-N-REP + 1) / 2
               MOVE WS-LAT(WS-K) TO WS-MED
           ELSE
               COMPUTE WS-K = WS-N-REP / 2
               COMPUTE WS-MED = (WS-LAT(WS-K) + WS-LAT(WS-K + 1)) / 2
           END-IF.

       MEDIAN-COMP.
           IF FUNCTION MOD(WS-N-REP, 2) = 1
               COMPUTE WS-K = (WS-N-REP + 1) / 2
               MOVE WS-COMP(WS-K) TO WS-MED
           ELSE
               COMPUTE WS-K = WS-N-REP / 2
               COMPUTE WS-MED = (WS-COMP(WS-K) + WS-COMP(WS-K + 1)) / 2
           END-IF.

      *> ---------- reports ----------
       PILOT-CREATION.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N-CREATED
               MOVE 0 TO WS-PILOT-TS(WS-I)
               PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-N-PROF
                   IF WS-P-ID(WS-J) = WS-DISP-ID(WS-I)
                       MOVE WS-P-TS(WS-J) TO WS-PILOT-TS(WS-I)
                   END-IF
               END-PERFORM
           END-PERFORM
           COMPUTE WS-N-GAPS = WS-N-CREATED - 1
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N-GAPS
               COMPUTE WS-GAPS(WS-I) =
                   WS-PILOT-TS(WS-I + 1) - WS-PILOT-TS(WS-I)
           END-PERFORM
           PERFORM SORT-GAPS
           PERFORM MEDIAN-GAPS
           DISPLAY X"0A" WITH NO ADVANCING
           DISPLAY "PILOT CREATION (Legionnaires I-X, sequential)"
           MOVE WS-N-CREATED TO ED-I4
           MOVE ED-I4 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  bots created                : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           COMPUTE WS-SPAN = WS-PILOT-TS(WS-N-CREATED) - WS-PILOT-TS(1)
           COMPUTE ED-2 ROUNDED = WS-SPAN
           MOVE ED-2 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  profile span, I to X (s)    : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           COMPUTE ED-2 ROUNDED = WS-MED
           MOVE ED-2 TO WS-A
           COMPUTE ED-2 ROUNDED = WS-GAPS(1)
           MOVE ED-2 TO WS-B
           COMPUTE ED-2 ROUNDED = WS-GAPS(WS-N-GAPS)
           MOVE ED-2 TO WS-C
           MOVE SPACES TO WS-OUT
           STRING "  spacing median / min / max  : "
               FUNCTION TRIM(WS-A) " / " FUNCTION TRIM(WS-B) " / "
               FUNCTION TRIM(WS-C) " s" DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           COMPUTE WS-SPAN = WS-PILOT-TS(1) - WS-START(1)
           COMPUTE ED-2 ROUNDED = WS-SPAN
           MOVE ED-2 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  first profile write (s)     : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           COMPUTE WS-SPAN = WS-DISP(WS-N-CREATED) - WS-START(1)
           COMPUTE ED-2 ROUNDED = WS-SPAN
           MOVE ED-2 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  start to 10th dispatch (s)  : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING).

       PILOT-REPLIES.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N-REP
               COMPUTE WS-LAT(WS-I) =
                   WS-R-ARR(WS-I) - WS-DISP(WS-R-N(WS-I))
               MOVE WS-R-COMP(WS-I) TO WS-COMP(WS-I)
               IF WS-R-ARR(WS-I) > WS-LAST-ARR
                   MOVE WS-R-ARR(WS-I) TO WS-LAST-ARR
               END-IF
           END-PERFORM
           DISPLAY X"0A" WITH NO ADVANCING
           DISPLAY "PILOT REPLIES (10 math missions)"
           MOVE WS-N-REP TO ED-I2
           MOVE WS-N-CREATED TO ED-I4
           MOVE SPACES TO WS-OUT
           STRING "  replies logged              : " FUNCTION TRIM(ED-I2)
               " of " FUNCTION TRIM(ED-I4) DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           COMPUTE WS-SPAN = WS-LAST-ARR - WS-START(1)
           COMPUTE ED-2 ROUNDED = WS-SPAN
           MOVE ED-2 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  first start to last reply   : " FUNCTION TRIM(WS-A) " s"
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           PERFORM SORT-LAT
           PERFORM MEDIAN-LAT
           COMPUTE ED-1 ROUNDED = WS-LAT(1)
           MOVE ED-1 TO WS-A
           COMPUTE ED-1 ROUNDED = WS-MED
           MOVE ED-1 TO WS-B
           COMPUTE ED-1 ROUNDED = WS-LAT(WS-N-REP)
           MOVE ED-1 TO WS-C
           MOVE SPACES TO WS-OUT
           STRING "  dispatch->reply min/med/max : "
               FUNCTION TRIM(WS-A) " / " FUNCTION TRIM(WS-B) " / "
               FUNCTION TRIM(WS-C) " s" DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           PERFORM SORT-COMP
           PERFORM MEDIAN-COMP
           COMPUTE ED-4 ROUNDED = WS-COMP(1)
           MOVE ED-4 TO WS-A
           COMPUTE ED-2 ROUNDED = WS-MED
           MOVE ED-2 TO WS-B
           COMPUTE ED-2 ROUNDED = WS-COMP(WS-N-REP)
           MOVE ED-2 TO WS-C
           MOVE SPACES TO WS-OUT
           STRING "  Python compute min/med/max  : "
               FUNCTION TRIM(WS-A) " / " FUNCTION TRIM(WS-B) " / "
               FUNCTION TRIM(WS-C) " s" DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           DISPLAY X"0A" WITH NO ADVANCING
           DISPLAY "   #  mission result"
           PERFORM SORT-REPLIES-BY-N
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N-REP
               MOVE SPACES TO WS-OUT
               MOVE WS-R-N(WS-I) TO ED-I2
               MOVE ED-I2 TO WS-A
               STRING "  " WS-A(1:2) "  "
                   FUNCTION TRIM(WS-R-SUMM(WS-I))
                   DELIMITED BY SIZE INTO WS-OUT
               DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
               COMPUTE WS-SPAN = WS-R-ARR(WS-I) - WS-DISP(WS-R-N(WS-I))
               COMPUTE ED-4 ROUNDED = WS-R-COMP(WS-I)
               MOVE ED-4 TO WS-A
               COMPUTE ED-1 ROUNDED = WS-SPAN
               MOVE ED-1 TO WS-B
               MOVE SPACES TO WS-OUT
               STRING "      compute " FUNCTION TRIM(WS-A)
                   " s, dispatch->reply " FUNCTION TRIM(WS-B) " s"
                   DELIMITED BY SIZE INTO WS-OUT
               DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           END-PERFORM.

       EXPANSION.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N-PROF
               MOVE "N" TO WS-IS-PILOT
               PERFORM VARYING WS-J FROM 1 BY 1
                   UNTIL WS-J > WS-N-CREATED
                   IF WS-DISP-ID(WS-J) = WS-P-ID(WS-I)
                       MOVE "Y" TO WS-IS-PILOT
                   END-IF
               END-PERFORM
               IF WS-IS-PILOT = "N"
                   ADD 1 TO WS-N-NEW
                   IF WS-P-TS(WS-I) < WS-NEW-MIN
                       MOVE WS-P-TS(WS-I) TO WS-NEW-MIN
                   END-IF
                   IF WS-P-TS(WS-I) > WS-NEW-MAX
                       MOVE WS-P-TS(WS-I) TO WS-NEW-MAX
                   END-IF
                   MOVE 0 TO WS-PTR
                   INSPECT WS-P-NAME(WS-I) TALLYING WS-PTR
                       FOR CHARACTERS BEFORE INITIAL " - "
                   MOVE WS-P-NAME(WS-I)(1:WS-PTR) TO WS-PREFIX
                   IF WS-PREFIX <> "Centurion"
                       AND WS-PREFIX <> "Legionnaire XI"
                       AND WS-PREFIX <> "Legionnaire XII"
                       AND WS-PREFIX <> "Legionnaire XIII"
                       AND WS-PREFIX <> "Legionnaire XIV"
                       AND WS-PREFIX <> "Legionnaire XV"
                       AND WS-PREFIX <> "Legionnaire XVI"
                       AND WS-PREFIX <> "Legionnaire XVII"
                       AND WS-PREFIX <> "Legionnaire XVIII"
                       AND WS-PREFIX <> "Legionnaire XIX"
                       AND WS-PREFIX <> "Legionnaire XX"
                       AND WS-PREFIX <> "Legionnaire XXI"
                       AND WS-PREFIX <> "Legionnaire XXII"
                       AND WS-PREFIX <> "Legionnaire XXIII"
                       AND WS-PREFIX <> "Legionnaire XXIV"
                       ADD 1 TO WS-N-WAVE
                       IF WS-P-TS(WS-I) < WS-WAVE-MIN
                           MOVE WS-P-TS(WS-I) TO WS-WAVE-MIN
                       END-IF
                       IF WS-P-TS(WS-I) > WS-WAVE-MAX
                           MOVE WS-P-TS(WS-I) TO WS-WAVE-MAX
                       END-IF
                   END-IF
               END-IF
           END-PERFORM
           DISPLAY X"0A" WITH NO ADVANCING
           DISPLAY "CENTURY EXPANSION (+90 bots)"
           MOVE WS-N-NEW TO ED-I4
           MOVE ED-I4 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  new bots                    : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           COMPUTE WS-SPAN = WS-NEW-MAX - WS-NEW-MIN
           COMPUTE ED-2 ROUNDED = WS-SPAN
           MOVE ED-2 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  first to last new (s)       : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           MOVE WS-N-WAVE TO ED-I4
           MOVE ED-I4 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  10-bot-wave bots (XXV-XCIX) : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           COMPUTE WS-SPAN = WS-WAVE-MAX - WS-WAVE-MIN
           COMPUTE ED-2 ROUNDED = WS-SPAN
           MOVE ED-2 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  XXV to XCIX span (s)        : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           COMPUTE WS-RATE = WS-SPAN / WS-N-WAVE
           COMPUTE ED-2 ROUNDED = WS-RATE
           MOVE ED-2 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  effective s/bot over span   : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING).

       ROSTER-STATS.
           DISPLAY X"0A" WITH NO ADVANCING
           DISPLAY "ROSTER"
           MOVE WS-N-ROSTER TO ED-I4
           MOVE ED-I4 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  bots on roster              : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           MOVE 0 TO WS-CNT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N-ROSTER
               MOVE "Y" TO WS-IS-PILOT
               PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J >= WS-I
                   IF WS-RO-ID(WS-J) = WS-RO-ID(WS-I)
                       MOVE "N" TO WS-IS-PILOT
                   END-IF
               END-PERFORM
               IF WS-IS-PILOT = "Y"
                   ADD 1 TO WS-CNT
               END-IF
           END-PERFORM
           MOVE WS-CNT TO ED-I4
           MOVE ED-I4 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  unique bot ids              : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           MOVE 0 TO WS-CNT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N-ROSTER
               MOVE 0 TO WS-PTR
               INSPECT WS-RO-NAME(WS-I) TALLYING WS-PTR
                   FOR CHARACTERS BEFORE INITIAL " - "
               MOVE WS-RO-NAME(WS-I)(WS-PTR + 4:) TO WS-CUR-NAME
               MOVE 0 TO WS-PTR
               INSPECT WS-CUR-NAME TALLYING WS-PTR
                   FOR CHARACTERS BEFORE INITIAL " - "
               MOVE WS-CUR-NAME(1:WS-PTR) TO WS-TMPS
               MOVE "Y" TO WS-IS-PILOT
               PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J >= WS-I
                   MOVE 0 TO WS-PTR
                   INSPECT WS-RO-NAME(WS-J) TALLYING WS-PTR
                       FOR CHARACTERS BEFORE INITIAL " - "
                   MOVE WS-RO-NAME(WS-J)(WS-PTR + 4:) TO WS-CUR-NAME
                   MOVE 0 TO WS-PTR
                   INSPECT WS-CUR-NAME TALLYING WS-PTR
                       FOR CHARACTERS BEFORE INITIAL " - "
                   IF WS-CUR-NAME(1:WS-PTR) = FUNCTION TRIM(WS-TMPS)
                       MOVE "N" TO WS-IS-PILOT
                   END-IF
               END-PERFORM
               IF WS-IS-PILOT = "Y"
                   ADD 1 TO WS-CNT
               END-IF
           END-PERFORM
           MOVE WS-CNT TO ED-I4
           MOVE ED-I4 TO WS-A
           MOVE SPACES TO WS-OUT
           STRING "  unique Roman names          : " FUNCTION TRIM(WS-A)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING)
           PERFORM SHOW-ROLE-PRIOR
           .

       SHOW-ONE-ROLE.
           MOVE 0 TO WS-CNT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N-ROLE
               IF WS-ROLE-NAME(WS-I) = WS-ROLE-ORDER
                   MOVE WS-ROLE-CNT(WS-I) TO WS-CNT
               END-IF
           END-PERFORM
           MOVE WS-CNT TO ED-I4
           MOVE SPACES TO WS-OUT
           MOVE WS-ROLE-ORDER TO WS-ROLE-PAD
           MOVE ED-I4 TO WS-B
           STRING "  " WS-ROLE-PAD " : " FUNCTION TRIM(WS-B)
               DELIMITED BY SIZE INTO WS-OUT
           DISPLAY FUNCTION TRIM(WS-OUT TRAILING).

       SHOW-ROLE-PRIOR.
           MOVE "Centurio Prior" TO WS-ROLE-ORDER
           PERFORM SHOW-ONE-ROLE
           MOVE "Optio" TO WS-ROLE-ORDER
           PERFORM SHOW-ONE-ROLE
           MOVE "Signifer" TO WS-ROLE-ORDER
           PERFORM SHOW-ONE-ROLE
           MOVE "Tesserarius" TO WS-ROLE-ORDER
           PERFORM SHOW-ONE-ROLE
           MOVE "Cornicen" TO WS-ROLE-ORDER
           PERFORM SHOW-ONE-ROLE
           MOVE "Tubicen" TO WS-ROLE-ORDER
           PERFORM SHOW-ONE-ROLE
           MOVE "Decanus" TO WS-ROLE-ORDER
           PERFORM SHOW-ONE-ROLE
           MOVE "Miles" TO WS-ROLE-ORDER
           PERFORM SHOW-ONE-ROLE.
