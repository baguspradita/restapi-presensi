<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Presensi extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'nip',
        'nama',
        'waktu_masuk',
        'waktu_pulang',
        'tanggal',
    ];

    protected $casts = [
        'waktu_masuk' => 'datetime',
        'waktu_pulang' => 'datetime',
        'tanggal' => 'date',
    ];

    /**
     * Get the user that owns the presensi.
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
