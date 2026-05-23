<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Abonnement extends Model
{
    use HasFactory;

    protected $table = 'abonnements';

    protected $fillable = [
        'utilisateur_id',
        'usertype',
        'type',
        'datedebut',
        'datefin',
        'prix',
        'actif',
        'recuimage',
        'statutpaiement',
    ];

    protected $casts = [
        'datedebut' => 'date',
        'datefin' => 'date',
        'actif' => 'boolean',
        'prix' => 'decimal:2',
    ];

    public function utilisateur()
    {
        return $this->belongsTo(Utilisateur::class, 'utilisateur_id');
    }

    public function scopeActive($query)
    {
        return $query->where('actif', true)
            ->where('datefin', '>=', now())
            ->where('statutpaiement', 'confirme');
    }
}