<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Lesson extends Model
{
    use HasFactory;

    protected $fillable = [
        'title',
        'description',
        'subject',
        'level',
        'content',
        'duration',
        'tags',
    ];

    protected $casts = [
        'tags' => 'array',
    ];

    /**
     * Get the quiz questions for this lesson.
     */
    public function quizQuestions()
    {
        return $this->hasMany(QuizQuestion::class);
    }

    /**
     * Get the lesson with quiz questions loaded.
     */
    public function getWithQuiz()
    {
        return $this->load('quizQuestions');
    }
}