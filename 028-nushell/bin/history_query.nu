module internal {
    export def fatal [error: string, help?: string] {
        use ../log.nu fatal
        fatal "history query" $error $help
    }
}

# Query commands in history.
#
# Only support sqlite3 format history storage.
export def "history query" [
    --duration (-d): duration # Filter commands that start within time range of duration.
    --limit (-l): int = 10 # Maximum item counts when query.
    --show-time # Show command start time.
    --aesc # Show result in aesc order, recent command most bottom of output.
    keyword?: glob # Keyword to query command by its name.
]: oneof<nothing, string> -> oneof<list<string>, table> {
    use internal *

    if not $nu.history-enabled {
        fatal "history not enabled"
    }

    if $env.config.history.file_format != "sqlite" {
        fatal $"only support sqlite format history storage format, now is \"($env.config.history.file_format)\""
    }

    if $limit < 1 {
        fatal "limit (--limit, -l) should not less than 1"
    }

    let database = if not ($nu.history-path | path exists) {
        fatal "history database not exists"
    } else {
        open $nu.history-path
    }

    mut params = {}

    let where_clause: string = if $keyword != null {
        $params.where_pattern = $"*($keyword | into string)*"
        $"WHERE command_line GLOB :where_pattern"
    } else {
        ""
    }

    # `limit` plus 1 to not count the current query command item.
    let stmt = $"SELECT start_timestamp, command_line FROM history ($where_clause) ORDER BY start_timestamp DESC LIMIT ($limit + 1)"

    let need_transform_time = (($duration != null) or $show_time)

    # Sanity check?
    # let x = $database | query db "SELECT * FROM sqlite_master"
    # Columns in history table.
    # item_id, start_timestamp, command, session_id, hostname, cwd, duration, exit_status, idx
    #
    # The last `skip 1` skips item of current history command.
    mut query_result = $database | query db $stmt -p $params | skip 1 | rename --column {start_timestamp: time}


    if $need_transform_time {
        $query_result = $query_result | record apply {time: {$in / 1000 | into int | into datetime -f "%s"}}
    }


    if $duration != null {
        let now = date now
        $query_result = $query_result | where {$now - $in.time <= $duration}
    }

    if not $show_time {
        $query_result = $query_result | reject time
    }

    $query_result
}
