Analyze the performance of the provided code and suggest optimizations.

Guidelines:

1. **Profile First**: Identify actual bottlenecks before optimizing
   - Use profiling tools (cProfile, line_profiler, py-spy)
   - Focus on hot paths and frequently called functions

2. **Analyze Common Issues**:
   - Algorithmic complexity (O(n²) → O(n log n))
   - Redundant computations or database queries
   - Inefficient data structures
   - Memory allocation patterns
   - I/O bottlenecks

3. **Provide 3-5 Specific Optimizations**:
   - Prioritize high-impact changes
   - Include code examples showing before/after
   - Explain WHY each optimization helps

4. **Consider Trade-offs**:
   - Code readability vs performance gain
   - Memory usage vs speed
   - Maintainability and complexity costs

5. **Benchmark**: Show how to measure improvements with concrete timing examples

Remember: Avoid premature optimization. Focus on real bottlenecks with measurable impact.
