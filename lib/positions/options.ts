import type { FieldGroup } from "@/components/submissions/submission-form";
import { createClient } from "@/lib/supabase/server";

type Area = { name: string; slug: string; display_order: number };
type PositionRef = { id: string; name: string; slug: string };

type PositionRow = {
  areas: Area | Area[];
  positions: PositionRef | PositionRef[];
};

function one<T>(value: T | T[]): T {
  return Array.isArray(value) ? value[0] : value;
}

/**
 * Every position, grouped by the area it primarily belongs to, ready for a
 * <select>. slugToId lets a page preselect a position from a ?position=slug link.
 */
export async function getPositionOptions() {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("position_areas")
    .select(
      `
      areas!inner (
        name,
        slug,
        display_order
      ),
      positions!position_areas_position_id_fkey!inner (
        id,
        name,
        slug
      )
    `,
    )
    .eq("is_primary", true);

  if (error) {
    throw new Error(`Failed to load positions: ${error.message}`);
  }

  const rows = (data as unknown as PositionRow[]).map((row) => ({
    area: one(row.areas),
    position: one(row.positions),
  }));

  rows.sort(
    (a, b) =>
      a.area.display_order - b.area.display_order ||
      a.position.name.localeCompare(b.position.name),
  );

  const groups = new Map<string, FieldGroup>();
  const slugToId = new Map<string, string>();

  for (const { area, position } of rows) {
    const group = groups.get(area.slug) ?? { label: area.name, options: [] };

    group.options.push({ value: position.id, label: position.name });
    groups.set(area.slug, group);
    slugToId.set(position.slug, position.id);
  }

  return { groups: [...groups.values()], slugToId };
}
