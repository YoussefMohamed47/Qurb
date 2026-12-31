package com.youssef.qurb.nowbar

/** The notification types compared in Phase 1. Each one adds to the one before. */
enum class NowBarVariant {
    /** A: a standard Android Live Update. */
    OFFICIAL,

    /** B: variant A plus Samsung's automation extra. */
    AUTOMATION,

    /** C: variant B plus Samsung's custom views: the painted sky and the five prayers. */
    CUSTOM,
}
