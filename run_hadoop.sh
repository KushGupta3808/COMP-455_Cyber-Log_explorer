#!/usr/bin/env bash
# Part A - Data preparation and core counting (Eesha)
# The same steps on a Hadoop cluster, using Hadoop Streaming (Lecture 4).
# The Python files are exactly the same ones run_all.sh uses.
#
# Before running, set the path to the streaming jar, for example:
#   export STREAMING_JAR=$HADOOP_HOME/share/hadoop/tools/lib/hadoop-streaming-*.jar

BASE=/user/$USER/cyberlog

# Upload the data to HDFS
hdfs dfs -mkdir -p $BASE/input
hdfs dfs -put -f data/security_logs.csv $BASE/input/

# Remove old output folders (Hadoop will not write into a folder that exists)
hdfs dfs -rm -r -f $BASE/clean $BASE/by_type $BASE/active_hosts $BASE/by_host $BASE/by_user $BASE/by_hour

# Step 1: clean and remove duplicates
hadoop jar $STREAMING_JAR \
  -input $BASE/input -output $BASE/clean \
  -mapper "python3 clean_mapper.py" -reducer "python3 dedupe_reducer.py" \
  -file clean_mapper.py -file dedupe_reducer.py

# Step 2: events of each type (reducer_count.py also used as the combiner)
hadoop jar $STREAMING_JAR \
  -input $BASE/clean -output $BASE/by_type \
  -mapper "python3 mapper_event_type.py" -combiner "python3 reducer_count.py" \
  -reducer "python3 reducer_count.py" \
  -file mapper_event_type.py -file reducer_count.py

# Step 3: events per host (most active hosts)
hadoop jar $STREAMING_JAR \
  -input $BASE/clean -output $BASE/active_hosts \
  -mapper "python3 mapper_events_by_host.py" -combiner "python3 reducer_count.py" \
  -reducer "python3 reducer_count.py" \
  -file mapper_events_by_host.py -file reducer_count.py

# Step 4: failed logins per host
hadoop jar $STREAMING_JAR \
  -input $BASE/clean -output $BASE/by_host \
  -mapper "python3 mapper_failed_by_host.py" -combiner "python3 reducer_count.py" \
  -reducer "python3 reducer_count.py" \
  -file mapper_failed_by_host.py -file reducer_count.py

# Step 5: failed logins per user
hadoop jar $STREAMING_JAR \
  -input $BASE/clean -output $BASE/by_user \
  -mapper "python3 mapper_failed_by_user.py" -combiner "python3 reducer_count.py" \
  -reducer "python3 reducer_count.py" \
  -file mapper_failed_by_user.py -file reducer_count.py

# Step 6: failed logins per one-hour window
hadoop jar $STREAMING_JAR \
  -input $BASE/clean -output $BASE/by_hour \
  -mapper "python3 mapper_failed_by_hour.py" -combiner "python3 reducer_count.py" \
  -reducer "python3 reducer_count.py" \
  -file mapper_failed_by_hour.py -file reducer_count.py

# Top-K: the totals are small, so we read them back and pick the top ones
hdfs dfs -cat $BASE/active_hosts/part-* | python3 top_k.py 3
hdfs dfs -cat $BASE/by_host/part-* | python3 top_k.py 3
hdfs dfs -cat $BASE/by_user/part-* | python3 top_k.py 3
hdfs dfs -cat $BASE/by_hour/part-* | python3 top_k.py 5
