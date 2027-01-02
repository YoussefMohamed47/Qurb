package com.youssef.qurb.widget

/** The part of the closed Now Bar, at its left end, where the fill fades out before Samsung cuts it. */
private const val LEFT_FADE = .2f

/** How strong the fill is [at] a place, from 0 at the left end of the closed Now Bar to 1 at the right. */
data class FadeStop(val at: Float, val alpha: Float)

/**
 * The fill of the closed Now Bar at [progress], from its edge to the right end. It is clear at both ends of the
 * view, where Samsung cuts it. Further in, its edge keeps the full colour and shows the progress.
 */
fun fillFade(progress: Int): List<FadeStop> {
    val edge = (100 - progress) / 100f
    if (edge >= LEFT_FADE) return listOf(FadeStop(edge, 1f), FadeStop(1f, 0f))
    return listOf(
        FadeStop(edge, edge / LEFT_FADE),
        FadeStop(LEFT_FADE, (1 - LEFT_FADE) / (1 - edge)),
        FadeStop(1f, 0f),
    )
}
