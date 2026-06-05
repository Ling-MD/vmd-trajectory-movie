from PIL import Image
import os

# 定义源文件夹和目标文件夹
source_folder = "./"  # 替换为你的TGA图片路径
target_folder = "./"

# 确保目标文件夹存在
if not os.path.exists(target_folder):
    os.makedirs(target_folder)

# 遍历文件夹中的所有TGA文件并转换为PNG
for file_name in os.listdir(source_folder):
    if file_name.endswith(".tga"):
        tga_path = os.path.join(source_folder, file_name)
        png_path = os.path.join(target_folder, file_name.replace(".tga", ".png"))

        # 打开TGA文件并保存为PNG格式
        with Image.open(tga_path) as img:
            img.save(png_path, "PNG")
        print(f"转换完成：{file_name} -> {png_path}")

print("所有文件已转换完成！")
