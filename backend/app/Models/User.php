<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'level',
        'preferred_subjects',
        'completed_lessons',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var array<int, string>
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'email_verified_at' => 'datetime',
        'password' => 'hashed',
        'preferred_subjects' => 'array',
        'completed_lessons' => 'array',
    ];

    /**
     * Get the recommended lessons for this user.
     */
    public function getRecommendedLessons()
    {
        $query = Lesson::where('level', '<=', $this->level + 1)
                      ->where('level', '>=', max(1, $this->level - 1));

        if ($this->preferred_subjects) {
            $query->whereIn('subject', $this->preferred_subjects);
        }

        return $query->whereNotIn('id', $this->completed_lessons ?? [])
                    ->orderBy('level')
                    ->take(5)
                    ->get();
    }
}