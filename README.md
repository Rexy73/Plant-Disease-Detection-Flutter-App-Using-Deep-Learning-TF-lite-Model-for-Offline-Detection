# 🌿 Plant Disease Detection App using Deep Learning

An end-to-end offline mobile application for real-time plant leaf disease diagnosis across **38 crop-disease categories**. Built with a custom Convolutional Neural Network (CNN) in **TensorFlow/Keras**, converted to **TensorFlow Lite (`.tflite`)**, and deployed on Android/iOS using **Flutter**.

---

## 📌 Overview

Early detection of plant diseases is critical for minimizing crop loss. This project decouples model training from edge deployment:
1. **Deep Learning Pipeline (Python / TensorFlow / Keras):** Trains a custom 4-block CNN on `128 × 128` RGB leaf images and evaluates predictions via Jupyter notebooks.
2. **Edge Optimization (TFLite):** Converts the trained Keras model (`trained_plant_disease_model.keras`) into a lightweight `plant_model.tflite` binary for low-latency, zero-internet on-device inference.
3. **Mobile Client (Flutter / Dart):** Captures or picks leaf images from the device camera/gallery and runs local inference via `tflite_flutter`.

---

## 🧠 Model Architecture

The classifier (`sequential_1`) processes `128 × 128 × 3` RGB inputs through four paired `Conv2D` + `MaxPooling2D` blocks followed by a regularized dense classification head:

| Layer Type | Output Shape | Parameters | Notes |
| :--- | :--- | :--- | :--- |
| **Conv2D + MaxPooling2D (Block 1)** | `(64, 64, 32)` | `10,144` | Initial spatial feature extraction |
| **Conv2D + MaxPooling2D (Block 2)** | `(32, 32, 64)` | `55,424` | Mid-level texture & lesion patterns |
| **Conv2D + MaxPooling2D (Block 3)** | `(16, 16, 128)` | `221,440` | Complex venation & discoloration features |
| **Conv2D + MaxPooling2D (Block 4)** | `(8, 8, 256)` | `885,248` | High-level semantic representations |
| **Flatten** | `(16384)` | `0` | Spatial-to-vector transition |
| **Dropout + Dense (`1500`) + Dropout** | `(1500)` | `24,577,500` | Fully connected feature aggregation & regularization |
| **Dense (`38` Classes)** | `(38)` | `57,038` | Multi-class output logits |

* **Total Trainable Parameters:** `25,806,794` (~98.45 MB in `.keras` format)
* **Supported Classes:** 38 healthy and diseased plant leaf categories (Apple, Blueberry, Cherry, Corn, Grape, Orange, Peach, Bell Pepper, Potato, Raspberry, Soybean, Squash, Strawberry, Tomato).

---

## 🛠️ Tech Stack

* **Machine Learning & Training:** Python, TensorFlow, Keras (`tf.data.Dataset`), NumPy, Matplotlib, OpenCV
* **Edge Deployment:** TensorFlow Lite (`plant_model.tflite`)
* **Mobile Application:** Flutter, Dart (`tflite_flutter`, `image_picker`)

---

## 📂 Project Structure

```text
plant-disease-detection/
├── model/
│   ├── Train_Plant_Disease.ipynb      # Model architecture, training, and validation
│   ├── Test_Plant_Disease.ipynb       # Single-image inference & visualization
│   ├── trained_plant_disease_model.keras
│   └── plant_model.tflite             # Converted TFLite model for mobile edge inference
├── mobile_app/
│   ├── android/
│   ├── ios/
│   ├── assets/
│   │   ├── plant_model.tflite
│   │   └── labels.txt                 # 38 class labels mapped to output indices
│   ├── lib/
│   │   └── main.dart                  # Flutter UI, image preprocessing & TFLite interpreter
│   └── pubspec.yaml
└── README.md
