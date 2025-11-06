# Read CSV
data <- read.csv("results.csv")

# Calculate speedup
data$Speedup <- data$CPU.ms. / data$GPU.ms.

# Base plot comparing times
plot(data$Size, data$CPU.ms.,
     type="b", log="x", col="red", pch=19, lwd=2,
     xlab="Array Size (log scale)",
     ylab="Time (ms)",
     main="CPU vs GPU Multiplication Time")
lines(data$Size, data$GPU.ms., type="b", col="blue", pch=17, lwd=2)
legend("topleft", legend=c("CPU", "GPU"), col=c("red","blue"), pch=c(19,17), lwd=2)

# Optional: plot speedup
plot(data$Size, data$Speedup,
     type="b", log="x", col="darkgreen", pch=19, lwd=2,
     xlab="Array Size (log scale)",
     ylab="Speedup (CPU time / GPU time)",
     main="GPU Speedup vs Array Size")
abline(h=1, col="gray", lty=2)
