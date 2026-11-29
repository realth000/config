export def info [keyword: string, content: string] {
    print $"[($keyword)] ($content)"
}

export def fatal [
    keyword: string
    error: string
    help?: string
] {
    error make --unspanned {
        msg: $"[($keyword)] ($error)"
        help: $help
    }
}
