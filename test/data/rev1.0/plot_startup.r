require(ggplot2)

data <- read.csv("in_100u_clean.csv")
data$time <- data$time * 1000
mycolors <- c("Vin" = "black", "Vout" = "red")

myplot <- ggplot() +
    theme_linedraw() +
    theme(title = element_text(size = 18), text = element_text(size = 14)) +
    geom_line(
        aes(x = time, y = vin, color = "Vin"),
        data = data,
        linewidth = 1,
    ) +
    geom_line(
        aes(x = time, y = vout, color = "Vout"),
        data = data,
        linewidth = 1,
    ) +
    xlab("Time (ms)") +
    ylab("Voltage (V)") +
    scale_color_manual(values = mycolors, name = "")

# print(myplot)
ggsave("startup.png", myplot, width = 8, height = 5, dpi = 300)