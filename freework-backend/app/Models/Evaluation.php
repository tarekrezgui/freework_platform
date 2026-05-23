<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Evaluation extends Model
{
    protected $table = 'evaluations';
    
    public $incrementing = false;
    protected $primaryKey = ['from_user_id', 'to_user_id'];

    protected $fillable = [
        'from_user_id',
        'to_user_id',
        'note',
        'commentaire',
        'date_evaluation',
    ];

    public function sender() {
        return $this->belongsTo(Utilisateur::class, 'from_user_id');
    }

    public function receiver() {
        return $this->belongsTo(Utilisateur::class, 'to_user_id');
    }
}