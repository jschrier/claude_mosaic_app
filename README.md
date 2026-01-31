An attempt at the [mosaic app vibe coding](https://github.com/jschrier/mosaic_app) project, but in [Claude Code](https://code.claude.com/docs).  This burned about $3.20 of API credits.

# Try it

Deployed as [https://jschrier.github.io/claude_mosaic_app]

# Input Promps

I used the `/plan` command to generate an [initial plan](PLAN.md) (these get saved with whimsical names in the `~/.claude/plans/` directory), let it cook, then did iterative prompting.

That was actually pretty cool, and it asked clarifying questions.  It also read the content of my website (asking first).  

# Observations 

- There's a lot more whimsicalness to the Claude CLI. (I do **not** view that as a good thing)
- Iterations were **not** noticeably faster than codex (*despite what people say on the web*); in fact it seemed much slower.  It took a lot more back and forth to get things to be done, whereas codex seemed to one-shot things (*in agreement with general vibes on X*).   
- Arguably the web page looks a bit slicker and has extra functionality, but it is not a controlled experiment: I spent more time on prompting it, generated an initial plan, had some starting points from the exploratory codex
- Despite banging on the project for a few iterations, it still does not handle the color separation correctly---the color quantization that it implements merges colors that should be too far away.  I explored having it do things in LABcolor in a later round (as this is what Mathematica uses under the hood) but it was still pretty bad.
- **Conclusion** This reinforces my general feelings about vibe coding---it makes nice looking things, but only if you don't care too much about how it works under the hood and you don't care about it being correct.  
    - Whereas the [Mathematica version clocked in at 35 lines](reference.wls) (including comments and generous spacing) (versus 1000+ lines here! ), and I trust the masses, and it handles all the units and color blending in an intelligent way, although the resulting UI is a bit ugly.   


 
