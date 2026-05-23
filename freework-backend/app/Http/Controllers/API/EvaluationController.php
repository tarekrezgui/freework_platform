<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Evaluation;
use App\Models\Freelancer;
use Illuminate\Http\Request;

class EvaluationController extends Controller
{
    public function store(Request $request) {
        $request->validate([
            'to_user_id'  => 'required|exists:utilisateurs,id',
            'note'        => 'required|integer|min:1|max:5',
            'commentaire' => 'nullable|string',
        ]);

        $evaluation = Evaluation::updateOrCreate(
            ['from_user_id' => $request->user()->id, 'to_user_id' => $request->to_user_id],
            ['note' => $request->note, 'commentaire' => $request->commentaire, 'date_evaluation' => now()]
        );

        // Update target average if they are a freelancer
        $freelancer = Freelancer::where('utilisateur_id', $request->to_user_id)->first();
        if ($freelancer) {
            $avg = Evaluation::where('to_user_id', $request->to_user_id)->avg('note');
            $freelancer->update(['note_moyenne' => round($avg, 2)]);
        }

        return response()->json(['success' => true, 'evaluation' => $evaluation]);
    }

    public function freelancerEvaluations($userId) {
        $evaluations = Evaluation::with('sender')->where('to_user_id', $userId)->get();
        return response()->json($evaluations);
    }
}