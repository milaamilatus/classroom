<?php

namespace Database\Seeders;

use App\Models\Lesson;
use App\Models\QuizQuestion;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Create test user
        User::create([
            'name' => 'Siswa',
            'email' => 'test@example.com',
            'password' => Hash::make('password'),
            'level' => 1,
            'preferred_subjects' => ['Matematika', 'Fisika'],
            'completed_lessons' => [],
        ]);

        // Create lessons
        $lesson1 = Lesson::create([
            'title' => 'Pengantar Matematika',
            'description' => 'Konsep dasar aljabar dan aritmatika',
            'subject' => 'Matematika',
            'level' => 1,
            'content' => 'Pelajaran ini mencakup operasi matematika dasar termasuk penjumlahan, pengurangan, perkalian, dan pembagian.',
            'duration' => 30,
            'tags' => ['aljabar', 'aritmatika', 'dasar'],
        ]);

        $lesson2 = Lesson::create([
            'title' => 'Konsep Fisika Dasar',
            'description' => 'Memahami gerak dan gaya',
            'subject' => 'Fisika',
            'level' => 1,
            'content' => 'Pelajari hukum Newton dan mekanika dasar.',
            'duration' => 45,
            'tags' => ['fisika', 'gerak', 'gaya'],
        ]);

        $lesson3 = Lesson::create([
            'title' => 'Dasar-Dasar Kimia',
            'description' => 'Unsur, senyawa, dan reaksi',
            'subject' => 'Kimia',
            'level' => 2,
            'content' => 'Pengantar tabel periodik dan reaksi kimia.',
            'duration' => 40,
            'tags' => ['kimia', 'unsur', 'reaksi'],
        ]);

        $lesson4 = Lesson::create([
            'title' => 'Aljabar Lanjutan',
            'description' => 'Persamaan kuadrat dan fungsi',
            'subject' => 'Matematika',
            'level' => 3,
            'content' => 'Menyelesaikan persamaan kuadrat dan memahami fungsi.',
            'duration' => 60,
            'tags' => ['aljabar', 'persamaan', 'fungsi'],
        ]);

        // Create quiz questions
        QuizQuestion::create([
            'lesson_id' => $lesson1->id,
            'question' => 'Berapa 2 + 2?',
            'options' => ['3', '4', '5', '6'],
            'correct_answer_index' => 1,
        ]);

        QuizQuestion::create([
            'lesson_id' => $lesson1->id,
            'question' => 'Berapa 10 - 3?',
            'options' => ['6', '7', '8', '9'],
            'correct_answer_index' => 1,
        ]);

        QuizQuestion::create([
            'lesson_id' => $lesson2->id,
            'question' => 'Apa satuan SI untuk gaya?',
            'options' => ['Newton', 'Joule', 'Watt', 'Pascal'],
            'correct_answer_index' => 0,
        ]);

        QuizQuestion::create([
            'lesson_id' => $lesson3->id,
            'question' => 'Apa itu H2O?',
            'options' => ['Hidrogen', 'Air', 'Oksigen', 'Karbon dioksida'],
            'correct_answer_index' => 1,
        ]);

        QuizQuestion::create([
            'lesson_id' => $lesson4->id,
            'question' => 'Apa rumus kuadrat?',
            'options' => ['x = -b ± √(b²-4ac)/2a', 'E=mc²', 'F=ma', 'PV=nRT'],
            'correct_answer_index' => 0,
        ]);
    }
}