"use server";

import { revalidatePath } from "next/cache";
import { getCurrentProfile, isStaff } from "@/lib/auth/profile";
import type { FormState } from "@/lib/submissions/types";
import { parseYouTubeUrl } from "@/lib/submissions/youtube";
import {
  APPLICABILITIES,
  DIFFICULTIES,
  PERSPECTIVES,
  TECHNIQUE_TYPES,
  values as optionValues,
} from "@/lib/techniques/options";
import { createClient } from "@/lib/supabase/server";

const UUID =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

type Values = Record<string, string>;

function readText(formData: FormData, name: string): string {
  const value = formData.get(name);

  return typeof value === "string" ? value.trim() : "";
}

function fail(
  message: string,
  values: Values,
  fieldErrors: Record<string, string> = {},
): FormState {
  return { status: "error", message, fieldErrors, values };
}

function describeError(error: { code?: string; message: string }) {
  if (error.code === "42501") {
    return "Only admins can add techniques directly.";
  }

  if (error.code === "P0002") {
    return "That position no longer exists.";
  }

  if (error.code === "23505") {
    return "A technique with this name was just added. Please try again.";
  }

  if (error.code === "23514") {
    return "Some of the values are not allowed. Please check the form.";
  }

  console.error(`create_technique failed: ${error.code} ${error.message}`);

  return "The technique could not be saved. Please try again.";
}

export async function createTechnique(
  _previous: FormState,
  formData: FormData,
): Promise<FormState> {
  const values: Values = {
    name: readText(formData, "name"),
    position_id: readText(formData, "position_id"),
    perspective: readText(formData, "perspective"),
    technique_type: readText(formData, "technique_type"),
    difficulty: readText(formData, "difficulty") || "beginner",
    applicability: readText(formData, "applicability") || "both",
    description: readText(formData, "description"),
    youtube_url: readText(formData, "youtube_url"),
    video_title: readText(formData, "video_title"),
    channel_name: readText(formData, "channel_name"),
  };

  const profile = await getCurrentProfile();

  if (!profile) {
    console.warn("createTechnique refused: not logged in");
    return fail("Please log in.", values);
  }

  if (!isStaff(profile)) {
    console.warn(`createTechnique refused: user ${profile.id} is not staff`);

    return fail(
      "Only admins can add techniques directly. Use “Suggest a technique” instead.",
      values,
    );
  }

  const errors: Record<string, string> = {};

  if (values.name.length < 3) {
    errors.name = "Give the technique a name (at least 3 characters).";
  } else if (values.name.length > 200) {
    errors.name = "Keep the name under 200 characters.";
  }

  if (!UUID.test(values.position_id)) {
    errors.position_id = "Choose the position where the technique starts.";
  }

  if (!optionValues(PERSPECTIVES).includes(values.perspective)) {
    errors.perspective = "Choose who performs the technique.";
  }

  if (!optionValues(TECHNIQUE_TYPES).includes(values.technique_type)) {
    errors.technique_type = "Choose the type of technique.";
  }

  if (!optionValues(DIFFICULTIES).includes(values.difficulty)) {
    errors.difficulty = "Choose a difficulty.";
  }

  if (!optionValues(APPLICABILITIES).includes(values.applicability)) {
    errors.applicability = "Choose Gi, No-Gi or both.";
  }

  if (values.description.length > 2000) {
    errors.description = "Keep the description under 2000 characters.";
  }

  const video = values.youtube_url ? parseYouTubeUrl(values.youtube_url) : null;

  if (values.youtube_url && !video) {
    errors.youtube_url = "Enter a link to a YouTube video.";
  }

  if (values.video_title.length > 200) {
    errors.video_title = "Keep the video title under 200 characters.";
  }

  if (values.channel_name.length > 200) {
    errors.channel_name = "Keep the channel name under 200 characters.";
  }

  if (Object.keys(errors).length > 0) {
    return fail("Please fix the highlighted fields.", values, errors);
  }

  const supabase = await createClient();

  const { data, error } = await supabase.rpc("create_technique", {
    p_name: values.name,
    p_description: values.description || null,
    p_technique_type: values.technique_type,
    p_difficulty: values.difficulty,
    p_applicability: values.applicability,
    p_position_id: values.position_id,
    p_perspective: values.perspective,
    p_youtube_video_id: video?.videoId ?? null,
    p_video_title: values.video_title || null,
    p_channel_name: values.channel_name || null,
    p_start_seconds: video?.startSeconds ?? null,
  });

  if (error) {
    return fail(describeError(error), values);
  }

  const created = Array.isArray(data) ? data[0] : data;

  if (!created?.new_technique_slug) {
    return fail("The technique could not be saved. Please try again.", values);
  }

  revalidatePath("/", "layout");

  return {
    status: "success",
    message: `“${values.name}” was added and is now live.`,
    fieldErrors: {},
    values: {},
    link: {
      href: `/techniques/${created.new_technique_slug}`,
      label: "View technique",
    },
  };
}
