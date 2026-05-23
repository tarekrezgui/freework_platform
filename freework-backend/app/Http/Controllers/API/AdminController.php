<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Utilisateur;
use App\Models\Demande;
use App\Models\Freelancer;
use App\Models\Abonnement;
use Illuminate\Http\Request;

class AdminController extends Controller
{
    private function checkAdmin(Request $request)
    {
        if (!$request->user() || $request->user()->role !== 'admin') {
            return response()->json(['message' => 'Accès refusé: admins uniquement'], 403);
        }

        return null;
    }

    public function gererUtilisateurs(Request $request)
    {
        $denied = $this->checkAdmin($request);
        if ($denied) return $denied;

        $query = Utilisateur::with(['client.demandes', 'freelancer.specialites', 'abonnements']);

        if ($request->filled('q')) {
            $q = $request->q;
            $query->where(function ($sub) use ($q) {
                $sub->where('nom', 'like', "%{$q}%")
                    ->orWhere('prenom', 'like', "%{$q}%")
                    ->orWhere('email', 'like', "%{$q}%")
                    ->orWhere('numtel', 'like', "%{$q}%");
            });
        }

        if ($request->filled('role')) {
            $query->where('role', $request->role);
        }

        if ($request->filled('from')) {
            $query->whereDate('date_inscription', '>=', $request->from);
        }

        if ($request->filled('to')) {
            $query->whereDate('date_inscription', '<=', $request->to);
        }

        if ($request->filled('abonnement_type')) {
            $query->whereHas('abonnements', function ($sub) use ($request) {
                $sub->where('type', $request->abonnement_type);
            });
        }

        if ($request->filled('abonnement_status')) {
            $query->whereHas('abonnements', function ($sub) use ($request) {
                $sub->where('statutpaiement', $request->abonnement_status);
            });
        }

        if ($request->filled('abonnement_actif')) {
            $query->whereHas('abonnements', function ($sub) use ($request) {
                $sub->where('actif', filter_var($request->abonnement_actif, FILTER_VALIDATE_BOOLEAN));
            });
        }

        if ($request->filled('demande_q')) {
            $dq = $request->demande_q;
            $query->whereHas('client.demandes', function ($sub) use ($dq) {
                $sub->where('description', 'like', "%{$dq}%")
                    ->orWhere('statut', 'like', "%{$dq}%");
            });
        }

        if ($request->filled('specialite')) {
            $sp = $request->specialite;
            $query->whereHas('freelancer.specialites', function ($sub) use ($sp) {
                $sub->where('nom', 'like', "%{$sp}%");
            });
        }

        $utilisateurs = $query->orderBy('created_at', 'desc')->paginate(20)->appends($request->query());

        return response()->json($utilisateurs);
    }

    public function validerIdentite(Request $request, $id)
    {
        $denied = $this->checkAdmin($request);
        if ($denied) return $denied;

        $utilisateur = Utilisateur::findOrFail($id);

        return response()->json([
            'success' => true,
            'message' => "Identité de {$utilisateur->nom} validée",
            'utilisateur' => $utilisateur,
        ]);
    }

    public function consulterStatistiques(Request $request)
    {
        $denied = $this->checkAdmin($request);
        if ($denied) return $denied;

        $stats = [
            'total_utilisateurs' => Utilisateur::count(),
            'total_clients' => Utilisateur::where('role', 'client')->count(),
            'total_freelancers' => Utilisateur::where('role', 'freelancer')->count(),
            'total_demandes' => Demande::count(),
            'demandes_ouvertes' => Demande::where('statut', 'ouverte')->count(),
            'demandes_en_cours' => Demande::where('statut', 'en_cours')->count(),
            'demandes_fermees' => Demande::where('statut', 'fermee')->count(),
            'top_freelancers' => Freelancer::with('utilisateur')
                ->orderBy('note_moyenne', 'desc')
                ->take(5)
                ->get(),
            'abonnements_actifs' => Abonnement::where('actif', true)->count(),
            'revenus_total' => Abonnement::where('statutpaiement', 'confirme')->sum('prix'),
        ];

        return response()->json([
            'success' => true,
            'stats' => $stats,
        ]);
    }
}