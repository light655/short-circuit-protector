require(ggplot2)

data <- read.csv("short_current_clean.csv")
data$time <- data$time * 1000
data$vout <- data$vout * 3
data$iout <- data$iout / 2 * 1000
mycolors <- c("Iout" = "black", "Vout" = "red")

myplot <- ggplot() +
    theme_linedraw() +
    theme(title = element_text(size = 18), text = element_text(size = 14)) +
    geom_line(
        aes(x = time, y = iout, color = "Iout"),
        data = data,
        linewidth = 1,
    ) +
    geom_line(
        aes(x = time, y = vout * 200, color = "Vout"),
        data = data,
        linewidth = 1,
    ) +
    geom_vline(xintercept = 0, linetype = "dashed", color = "gray", linewidth = 1) +
    xlab("Time (ms)") +
    scale_y_continuous(
        name = "Current (mA)",
        sec.axis = sec_axis(~./200, name = "Voltage (V)")
    ) +
    scale_color_manual(values = mycolors, name = "")

# print(myplot)
ggsave("short_current.png", myplot, width = 8, height = 5, dpi = 300)