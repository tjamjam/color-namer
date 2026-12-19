import { useEffect, useState } from "react"
import { CHIPS } from "~lib/palette"
import { supabase } from "~lib/supabase"
import { MAX_GRID_CLUSTERS } from "~lib/useColorResults"
import type { RGB } from "~lib/useColorResults"

export interface AllResultsCluster {
  name:       string
  count:      number
  pool:       RGB[]   // user's chips for this name
  crowdPool:  RGB[]   // everyone's chips for this name in the user's language
}

const CROWD_POOL_PER_NAME = 60

function hexToRgb(hex: string): RGB | undefined {
  return CHIPS.find((c) => c.hex === hex)?.rgb
}

export function useAllResults(
  userToken: string | null,
  language:  string,
  enabled:   boolean,
) {
  const [clusters,    setClusters]    = useState<AllResultsCluster[] | null>(null)
  const [totalNamed,  setTotalNamed]  = useState(0)
  const [loading,     setLoading]     = useState(false)

  useEffect(() => {
    if (!enabled || !userToken) return
    let cancelled = false
    setLoading(true)

    ;(async () => {
      const { data, error } = await supabase
        .from("submissions")
        .select("color_hex, name, created_at")
        .eq("user_token", userToken)
        .eq("language",   language)
        .order("created_at", { ascending: false })

      if (cancelled) return
      if (error || !data) {
        setClusters([])
        setTotalNamed(0)
        setLoading(false)
        return
      }

      // Latest name per chip wins
      const latest = new Map<string, string>()
      for (const r of data) {
        if (!latest.has(r.color_hex)) latest.set(r.color_hex, r.name)
      }

      // Group hexes by name
      const buckets = new Map<string, string[]>()
      for (const [hex, name] of latest) {
        if (!buckets.has(name)) buckets.set(name, [])
        buckets.get(name)!.push(hex)
      }

      // Build user-side clusters first (sorted by user's count, capped)
      const userClusters = Array.from(buckets, ([name, hexes]) => ({
        name,
        count: hexes.length,
        pool:  hexes.map(hexToRgb).filter(Boolean) as RGB[],
      }))
      userClusters.sort((a, b) => b.count - a.count)
      const capped = userClusters.slice(0, MAX_GRID_CLUSTERS)
      const names  = capped.map((c) => c.name)

      // Fetch the crowd pool for each user-named term, in this language. One
      // query per name: a shared query hits PostgREST's max-rows limit and
      // drops the less common names.
      const crowdByName = new Map<string, RGB[]>()
      await Promise.all(
        names.map(async (name) => {
          const { data: crowd } = await supabase
            .from("color_name_counts")
            .select("color_hex")
            .eq("language", language)
            .eq("name", name)
            .order("count", { ascending: false })
            .limit(CROWD_POOL_PER_NAME)

          crowdByName.set(
            name,
            (crowd ?? [])
              .map((r) => hexToRgb(r.color_hex))
              .filter(Boolean) as RGB[]
          )
        })
      )
      if (cancelled) return

      const finalClusters: AllResultsCluster[] = capped.map((c) => ({
        ...c,
        crowdPool: crowdByName.get(c.name) ?? [],
      }))

      setClusters(finalClusters)
      setTotalNamed(latest.size)
      setLoading(false)
    })()

    return () => { cancelled = true }
  }, [userToken, language, enabled])

  return { clusters, totalNamed, loading }
}
