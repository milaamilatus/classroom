<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class QuizQuestion extends Model
{
    use HasFactory;

    protected $fillable = [
        'lesson_id',
        'question',
        'options',
        'correct_answer_index',
    ];

    protected $casts = [
        'options' => 'array',
    ];

    /**
     * Get the lesson that owns this quiz question.
     */
    public function lesson()
    {
        return $this->belongsTo(Lesson::class);
    }
}