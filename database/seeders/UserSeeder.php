<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Create Admin User
        User::create([
            'nama_lengkap' => 'Administrator System',
            'nip' => '199001012020011001',
            'email' => 'admin@example.com',
            'password' => Hash::make('password123'),
            'no_tlpn' => '081234567890',
            'jabatan' => 'Administrator',
            'departemen' => 'IT',
            'role' => 'admin',
        ]);

        // Create Regular Users
        User::create([
            'nama_lengkap' => 'John Michael Doe',
            'nip' => '199501012020011002',
            'email' => 'john@example.com',
            'password' => Hash::make('password123'),
            'no_tlpn' => '081234567891',
            'jabatan' => 'Staff IT',
            'departemen' => 'IT',
            'role' => 'user',
        ]);

        User::create([
            'nama_lengkap' => 'Jane Elizabeth Smith',
            'nip' => '199601012020012003',
            'email' => 'jane@example.com',
            'password' => Hash::make('password123'),
            'no_tlpn' => '081234567892',
            'jabatan' => 'Staff HR',
            'departemen' => 'HR',
            'role' => 'user',
        ]);

        User::create([
            'nama_lengkap' => 'Bob William Johnson',
            'nip' => '199701012020011004',
            'email' => 'bob@example.com',
            'password' => Hash::make('password123'),
            'no_tlpn' => '081234567893',
            'jabatan' => 'Staff Keuangan',
            'departemen' => 'Keuangan',
            'role' => 'user',
        ]);

        User::create([
            'nama_lengkap' => 'Alice Marie Williams',
            'nip' => '199801012020012005',
            'email' => 'alice@example.com',
            'password' => Hash::make('password123'),
            'no_tlpn' => '081234567894',
            'jabatan' => 'Staff Marketing',
            'departemen' => 'Marketing',
            'role' => 'user',
        ]);

        // Create Test User
        User::create([
            'nama_lengkap' => 'Test Account User',
            'nip' => '199901012020011006',
            'email' => 'test@example.com',
            'password' => Hash::make('password123'),
            'no_tlpn' => '081234567895',
            'jabatan' => 'Staff Testing',
            'departemen' => 'QA',
            'role' => 'user',
        ]);

        $this->command->info('Users seeded successfully!');
    }
}
