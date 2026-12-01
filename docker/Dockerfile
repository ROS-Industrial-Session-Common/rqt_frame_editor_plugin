FROM ros:jazzy-ros-base

# Cache dependency installation until package.xml changes.
COPY package.xml /tmp/frame-editor-deps/package.xml

# Install relevant ros packages and UR drivers
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        iputils-ping terminator \
        ros-jazzy-rqt-plot ros-jazzy-rviz2 ros-jazzy-turtlesim ros-jazzy-ur-robot-driver \
        ros-jazzy-rqt-joint-trajectory-controller ros-jazzy-ros2-control ros-jazzy-ros2-controllers \
    && rosdep update --rosdistro jazzy \
    && rosdep install --from-paths /tmp/frame-editor-deps --ignore-src --rosdistro jazzy -y \
    && rm -rf /var/lib/apt/lists/*

# Install Terminator's optional desktop integrations.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        gir1.2-keybinder-3.0 gir1.2-notify-0.7 librsvg2-common shared-mime-info \
        iproute2 \
    && rm -rf /var/lib/apt/lists/*

# Use the host user's IDs so files on the bind mount stay writable.
ARG USERNAME
ARG USER_UID
ARG USER_GID

RUN userdel -r ubuntu \
    && (getent group "$USER_GID" >/dev/null || groupadd --gid "$USER_GID" "$USERNAME") \
    && useradd --uid "$USER_UID" --gid "$USER_GID" --create-home --shell /bin/bash "$USERNAME"

# Copy sources for the image build; Compose mounts the live repo at runtime.
WORKDIR /workspace
COPY --chown=${USER_UID}:${USER_GID} . src/rqt_frame_editor_plugin/
RUN chown "$USER_UID:$USER_GID" /workspace
# Give sudo to container user
RUN printf '%s ALL=(ALL) NOPASSWD: ALL\n' "$USERNAME" > /etc/sudoers.d/container-user \
    && chmod 0440 /etc/sudoers.d/container-user
USER ${USERNAME}

# Give Terminator a writable per-user config.
RUN mkdir -p "$HOME/.config/terminator" \
    && touch "$HOME/.config/terminator/config"

# Build the plugin and source ROS and the overlay in each new Bash session.
RUN /ros_entrypoint.sh colcon build --packages-select frame_editor \
    && printf '\n%s\n' \
        'source /opt/ros/jazzy/setup.bash' \
        'source /workspace/install/local_setup.bash' >> "$HOME/.bashrc"

# Keep Terminator in this container's session without D-Bus reuse.
CMD ["terminator", "--no-dbus"]
