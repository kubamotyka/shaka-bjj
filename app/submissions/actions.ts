"use server";

import { revalidatePath } from "next/cache";
import { getCurrentProfile } from "@/lib/auth/profile";
import type { FormState } from "@/lib/submissions/types";
import { parseYouTubeUrl } from "@/lib/submissions/youtube";
import { createClient } from "@/lib/supabase/server";

const UUID =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const MAX_TITLE = 200;
const MAX_MESSAGE = 2000;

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

function succeed(message: string): FormState {
  return { status: "success", message, fieldErrors: {}, values: {} };
}

function fieldFail(values: Values, fieldErrors: Record<string, string>) {
  return fail("Please fix the highlighted fields.", values, fieldErrors);
}

type Submitter = { ok: true } | { ok: false; error: string };

async function getSubmitter(): Promise<Submitter> {
  const profile = await getCurrentProfile();

  if (!profile) {
    return { ok: false, error: "Please log in to send a submission." };
  }

  if (profile.is_banned) {
    return {
      ok: false,
      error: "Your account is restricted, so you cannot send submissions.",
    };
  }

  return { ok: true };
}

function describeInsertError(error: { code?: string; message: string }) {
  if (error.code === "P0001" && /pending/i.test(error.message)) {
    return "You already have 20 submissions waiting for review. Please try again once some have been reviewed.";
  }

  if (error.code === "42501") {
    return "You do not have permission to send submissions right now.";
  }

  if (error.code === "23503") {
    return "The item you are writing about no longer exists.";
  }

  if (error.code === "23514") {
    return "Some required details are missing or too long.";
  }

  console.error(`Submission insert failed: ${error.code} ${error.message}`);

  return "We could not save your submission. Please try again.";
}

async function insertSubmission(row: Record<string, string | null>) {
  const supabase = await createClient();
  const { error } = await supabase.from("submissions").insert(row);

  if (error) {
    return describeInsertError(error);
  }

  revalidatePath("/account/submissions");

  return null;
}

async function hasPendingDuplicate(
  match: Record<string, string>,
  videoIdFragment?: string,
) {
  const supabase = await createClient();

  // Row level security limits this to the current user's own submissions.
  let query = supabase
    .from("submissions")
    .select("id")
    .eq("status", "pending");

  for (const [column, value] of Object.entries(match)) {
    query = query.eq(column, value);
  }

  if (videoIdFragment) {
    query = query.ilike("youtube_url", `%${videoIdFragment}%`);
  }

  const { data } = await query.limit(1);

  return Boolean(data && data.length > 0);
}

// ---------------------------------------------------------------------------
// New technique
// ---------------------------------------------------------------------------

export async function suggestTechnique(
  _previous: FormState,
  formData: FormData,
): Promise<FormState> {
  const values: Values = {
    title: readText(formData, "title"),
    position_id: readText(formData, "position_id"),
    youtube_url: readText(formData, "youtube_url"),
    message: readText(formData, "message"),
  };

  const submitter = await getSubmitter();

  if (!submitter.ok) {
    return fail(submitter.error, values);
  }

  const errors: Record<string, string> = {};

  if (values.title.length < 3) {
    errors.title = "Give the technique a name (at least 3 characters).";
  } else if (values.title.length > MAX_TITLE) {
    errors.title = `Keep the name under ${MAX_TITLE} characters.`;
  }

  if (values.position_id && !UUID.test(values.position_id)) {
    errors.position_id = "Choose a position from the list.";
  }

  let youtubeUrl: string | null = null;

  if (values.youtube_url) {
    const parsed = parseYouTubeUrl(values.youtube_url);

    if (!parsed) {
      errors.youtube_url = "Enter a link to a YouTube video.";
    } else {
      youtubeUrl = parsed.canonicalUrl;
    }
  }

  if (values.message.length > MAX_MESSAGE) {
    errors.message = `Keep the note under ${MAX_MESSAGE} characters.`;
  }

  if (Object.keys(errors).length > 0) {
    return fieldFail(values, errors);
  }

  const problem = await insertSubmission({
    type: "new_technique",
    title: values.title,
    position_id: values.position_id || null,
    youtube_url: youtubeUrl,
    message: values.message || null,
  });

  if (problem) {
    return fail(problem, values);
  }

  return succeed(
    "Thanks! Your suggestion was sent. A reviewer will take a look at it.",
  );
}

// ---------------------------------------------------------------------------
// New video for an existing technique
// ---------------------------------------------------------------------------

export async function suggestVideo(
  _previous: FormState,
  formData: FormData,
): Promise<FormState> {
  const values: Values = {
    technique_id: readText(formData, "technique_id"),
    youtube_url: readText(formData, "youtube_url"),
    message: readText(formData, "message"),
  };

  const submitter = await getSubmitter();

  if (!submitter.ok) {
    return fail(submitter.error, values);
  }

  if (!UUID.test(values.technique_id)) {
    return fail("This technique could not be found.", values);
  }

  const errors: Record<string, string> = {};
  const parsed = values.youtube_url ? parseYouTubeUrl(values.youtube_url) : null;

  if (!values.youtube_url) {
    errors.youtube_url = "Paste the link to the video.";
  } else if (!parsed) {
    errors.youtube_url = "Enter a link to a YouTube video.";
  }

  if (values.message.length > MAX_MESSAGE) {
    errors.message = `Keep the note under ${MAX_MESSAGE} characters.`;
  }

  if (Object.keys(errors).length > 0 || !parsed) {
    return fieldFail(values, errors);
  }

  const supabase = await createClient();

  // Already listed for this technique?
  const { data: existing } = await supabase
    .from("technique_videos")
    .select("id, videos!inner(youtube_video_id)")
    .eq("technique_id", values.technique_id)
    .eq("videos.youtube_video_id", parsed.videoId)
    .limit(1);

  if (existing && existing.length > 0) {
    return fieldFail(values, {
      youtube_url: "This video is already listed for this technique.",
    });
  }

  // Already suggested by this user and still waiting?
  if (
    await hasPendingDuplicate(
      { type: "new_video", technique_id: values.technique_id },
      parsed.videoId,
    )
  ) {
    return fieldFail(values, {
      youtube_url: "You already suggested this video. It is waiting for review.",
    });
  }

  const problem = await insertSubmission({
    type: "new_video",
    technique_id: values.technique_id,
    youtube_url: parsed.canonicalUrl,
    message: values.message || null,
  });

  if (problem) {
    return fail(problem, values);
  }

  return succeed("Thanks! Your video suggestion was sent for review.");
}

// ---------------------------------------------------------------------------
// Problem with a video (does not work / wrong video)
// ---------------------------------------------------------------------------

export async function reportVideo(
  _previous: FormState,
  formData: FormData,
): Promise<FormState> {
  const values: Values = {
    video_id: readText(formData, "video_id"),
    kind: readText(formData, "kind") || "broken_link",
    message: readText(formData, "message"),
  };

  const submitter = await getSubmitter();

  if (!submitter.ok) {
    return fail(submitter.error, values);
  }

  if (!UUID.test(values.video_id)) {
    return fail("This video could not be found.", values);
  }

  if (values.kind !== "broken_link" && values.kind !== "incorrect_info") {
    return fail("Choose what is wrong with the video.", values);
  }

  const errors: Record<string, string> = {};

  if (values.kind === "incorrect_info" && values.message.length < 3) {
    errors.message = "Tell us briefly what is wrong with this video.";
  }

  if (values.message.length > MAX_MESSAGE) {
    errors.message = `Keep the details under ${MAX_MESSAGE} characters.`;
  }

  if (Object.keys(errors).length > 0) {
    return fieldFail(values, errors);
  }

  if (
    await hasPendingDuplicate({ type: values.kind, video_id: values.video_id })
  ) {
    return fail(
      "You already reported this video. It is waiting for review.",
      values,
    );
  }

  const problem = await insertSubmission({
    type: values.kind,
    video_id: values.video_id,
    message: values.message || null,
  });

  if (problem) {
    return fail(problem, values);
  }

  return succeed("Thanks! Your report was sent for review.");
}

// ---------------------------------------------------------------------------
// Mistake in a technique
// ---------------------------------------------------------------------------

export async function reportTechnique(
  _previous: FormState,
  formData: FormData,
): Promise<FormState> {
  const values: Values = {
    technique_id: readText(formData, "technique_id"),
    message: readText(formData, "message"),
  };

  const submitter = await getSubmitter();

  if (!submitter.ok) {
    return fail(submitter.error, values);
  }

  if (!UUID.test(values.technique_id)) {
    return fail("This technique could not be found.", values);
  }

  const errors: Record<string, string> = {};

  if (values.message.length < 5) {
    errors.message = "Describe what is wrong (at least 5 characters).";
  } else if (values.message.length > MAX_MESSAGE) {
    errors.message = `Keep the description under ${MAX_MESSAGE} characters.`;
  }

  if (Object.keys(errors).length > 0) {
    return fieldFail(values, errors);
  }

  const problem = await insertSubmission({
    type: "incorrect_info",
    technique_id: values.technique_id,
    message: values.message,
  });

  if (problem) {
    return fail(problem, values);
  }

  return succeed("Thanks! Your report was sent for review.");
}

// ---------------------------------------------------------------------------
// Withdraw a pending submission
// ---------------------------------------------------------------------------

export async function withdrawSubmission(formData: FormData): Promise<void> {
  const id = readText(formData, "id");

  if (!UUID.test(id)) {
    return;
  }

  const submitter = await getSubmitter();

  if (!submitter.ok) {
    return;
  }

  const supabase = await createClient();

  // Row level security only lets a user delete their own pending submissions.
  const { error } = await supabase
    .from("submissions")
    .delete()
    .eq("id", id)
    .eq("status", "pending");

  if (error) {
    console.error(`Withdraw failed: ${error.code} ${error.message}`);
    return;
  }

  revalidatePath("/account/submissions");
}
