<?php

namespace App\Http\Controllers;

use App\Models\Lesson;
use Illuminate\Http\Request;

class LessonController extends Controller
{
    /**
     * Get all lessons.
     */
    public function index()
    {
        $lessons = Lesson::with('quizQuestions')->get();

        return response()->json($lessons);
    }

    /**
     * Get a specific lesson.
     */
    public function show($id)
    {
        $lesson = Lesson::with('quizQuestions')->findOrFail($id);

        return response()->json($lesson);
    }

    /**
     * Get recommended lessons for authenticated user.
     */
    public function recommended(Request $request)
    {
        $user = $request->user();
        $recommendedLessons = $user->getRecommendedLessons();

        return response()->json($recommendedLessons->load('quizQuestions'));
    }

    /**
     * Complete a lesson for authenticated user.
     */
    public function complete(Request $request, $lessonId)
    {
        $user = $request->user();
        $lesson = Lesson::findOrFail($lessonId);

        $completedLessons = $user->completed_lessons ?? [];
        if (!in_array($lessonId, $completedLessons)) {
            $completedLessons[] = $lessonId;
            $user->update(['completed_lessons' => $completedLessons]);
        }

        return response()->json([
            'message' => 'Lesson completed successfully',
            'user' => $user
        ]);
    }

    /**
     * Update user preferences.
     */
    public function updatePreferences(Request $request)
    {
        $request->validate([
            'preferred_subjects' => 'array',
            'preferred_subjects.*' => 'string',
        ]);

        $user = $request->user();
        $user->update([
            'preferred_subjects' => $request->preferred_subjects,
        ]);

        return response()->json([
            'message' => 'Preferences updated successfully',
            'user' => $user
        ]);
    }
}