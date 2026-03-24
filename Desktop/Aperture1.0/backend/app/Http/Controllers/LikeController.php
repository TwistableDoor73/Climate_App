<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class LikeController extends Controller
{
    public function store(Request $request)
    {
        return auth()->user()->likes()->create([
            'post_id' => $request->post_id
        ]);
    }

    public function destroy($postId)
    {
        return auth()->user()->likes()->where('post_id', $postId)->delete();
    }
}
