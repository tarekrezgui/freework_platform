<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\Pivot;

class FreelancerSpecialite extends Pivot
{
    protected $table = 'freelancer_specialites';

    protected $fillable = [
        'freelancer_id',
        'specialite_id',
    ];

    public $timestamps = false;

    public function freelancer()
    {
        return $this->belongsTo(Freelancer::class);
    }

    public function specialite()
    {
        return $this->belongsTo(Specialite::class);
    }
}